import "dart:convert";
import "dart:io";
import "dart:typed_data";

import "package:archive/archive.dart";
import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hifumi/abstractions/dataset/@edition.dart";
import "package:hifumi/abstractions/sp_keyring.dart";
import "package:hifumi/abstractions/@symbols.dart";
import "package:hifumi/pages/quiz/card_pile/card_element.dart";
import "package:hifumi/services/ds_interface.dart";
import "package:hifumi/services/anki_importer.dart";
import "package:hifumi/services/sp_interface.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:sqlite3/sqlite3.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("imports vocabulary notes from an Anki package", () async {
    final Uint8List packageBytes = await File("tu_vung.apkg").readAsBytes();
    final lessons = await AnkiImporter.importPackageAsync(packageBytes);

    expect(lessons, isNotEmpty);
    expect(lessons.first.words, isNotEmpty);
    expect(lessons.first.words.first["kanji"], isNotEmpty);
    expect(lessons.first.words.first["meaning"], isNotEmpty);
    expect(
      lessons.expand((lesson) => lesson.words),
      everyElement(isNot(contains("audio"))),
    );
  });

  test("extracts referenced audio from an Anki package", () async {
    final Directory temp = Directory.systemTemp.createTempSync("anki-audio-");
    addTearDown(() => temp.deleteSync(recursive: true));
    final String databasePath = "${temp.path}\\collection.sqlite";
    final database = sqlite3.open(databasePath);
    database
      ..execute("CREATE TABLE col (models TEXT, decks TEXT)")
      ..execute("CREATE TABLE notes (id INTEGER, mid INTEGER, flds TEXT)")
      ..execute("CREATE TABLE cards (nid INTEGER, did INTEGER)")
      ..execute(
        "INSERT INTO col VALUES (?, ?)",
        [
          jsonEncode({
            "100": {
              "flds": [
                {"name": "Japanese"},
                {"name": "Reading"},
                {"name": "Meaning"},
              ],
            },
          }),
          jsonEncode({
            "1": {"name": "Audio deck"},
          }),
        ],
      )
      ..execute(
        "INSERT INTO notes VALUES (?, ?, ?)",
        [1, 100, "猫\u001fねこ\u001f[sound:cat.mp3]動物"],
      )
      ..execute("INSERT INTO cards VALUES (?, ?)", [1, 1]);
    database.close();

    final Archive package = Archive()
      ..addFile(
        ArchiveFile.bytes(
          "collection.anki2",
          await File(databasePath).readAsBytes(),
        ),
      )
      ..addFile(ArchiveFile.string("media", '{"0":"cat.mp3"}'))
      ..addFile(ArchiveFile.bytes("0", [1, 2, 3]));
    final Uint8List packageBytes = Uint8List.fromList(
      ZipEncoder().encode(package),
    );

    final lessons = await AnkiImporter.importPackageAsync(packageBytes);

    expect(lessons.single.title, "Audio deck");
    expect(lessons.single.words.single["audio"], base64Encode([1, 2, 3]));
    expect(lessons.single.words.single["audioName"], "cat.mp3");
  });

  test("loads an imported lesson and its pronunciation data", () async {
    final DSInterface dataset = DSInterface(
      bookOneEdition: Edition.first,
      bookTwoEdition: Edition.second,
      importedLessons: [
        {
          "id": 51,
          "title": "Custom deck",
          "words": [
            {
              "id": [51, 1],
              "edition": [1, 2],
              "kanji": "日本語",
              "kana": "にほんご",
              "meaning": {"vi": "tiếng Nhật"},
              "audio": "AQID",
              "audioName": "word.mp3",
            },
          ],
        },
      ],
    );
    await dataset.init();

    final word = dataset.getLessonAllWords(51, pruneEditions: true).single;
    expect(dataset.lessonTitle(51), "Custom deck");
    expect(word.withKanji, "日本語");
    expect(word.audioBytes, [1, 2, 3]);
    expect(word.audioName, "word.mp3");
  });

  test("keeps imported lesson selections when validating a backup", () async {
    SharedPreferences.setMockInitialValues({});
    final SPInterface settings = SPInterface();
    await settings.init();
    final DSInterface dataset = DSInterface(
      bookOneEdition: Edition.first,
      bookTwoEdition: Edition.second,
    );
    await dataset.init();
    final Map<String, dynamic> lesson = {
      "id": 51,
      "title": "Custom deck",
      "words": [
        {
          "id": [51, 1],
          "edition": [1, 2],
          "kanji": "日本語",
          "kana": "にほんご",
          "meaning": {"vi": "tiếng Nhật"},
        },
      ],
    };

    final Map<String, dynamic> validated = settings.validate(
      dataset,
      snapshot: {
        K.IMPORTED_ANKI_LESSONS: jsonEncode([lesson]),
        K.SELECTED_LESSONS: ["51"],
      },
    )!;

    expect(validated[K.SELECTED_LESSONS], ["51"]);
    expect(validated[K.IMPORTED_ANKI_LESSONS], isA<String>());
  });

  testWidgets("shows a play control when a flashcard has audio", (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CardElement(
            title: "Kanji",
            text: "日本語",
            symbols: Symbols.japanese,
            audioBytes: [1, 2, 3],
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
  });
}
