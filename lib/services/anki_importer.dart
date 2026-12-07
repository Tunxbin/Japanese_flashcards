import "dart:convert";
import "dart:typed_data";

import "package:archive/archive.dart";
import "package:sqlite3/common.dart"
    show CommonDatabase, CommonSqlite3, InMemoryFileSystem, OpenMode;
import "package:typed_data/typed_buffers.dart";

import "sqlite_runtime.dart";

class ImportedAnkiLesson {
  final String title;
  final List<Map<String, dynamic>> words;

  const ImportedAnkiLesson({required this.title, required this.words});
}

class AnkiImporter {
  static Future<List<ImportedAnkiLesson>> importPackageAsync(
    Uint8List bytes,
  ) async {
    final Archive archive = ZipDecoder().decodeBytes(bytes);
    final ArchiveFile? databaseFile =
        archive.find("collection.anki21") ?? archive.find("collection.anki2");
    if (databaseFile == null) {
      throw const FormatException("No Anki collection database was found.");
    }

    final ArchiveFile? mediaIndexFile = archive.find("media");
    final Map<String, dynamic> mediaIndex = mediaIndexFile == null
        ? <String, dynamic>{}
        : jsonDecode(utf8.decode(mediaIndexFile.content as List<int>))
              as Map<String, dynamic>;
    final Map<String, Uint8List> media = {
      for (final entry in mediaIndex.entries)
        if (archive.find(entry.key) case final ArchiveFile file)
          entry.value as String: Uint8List.fromList(file.content as List<int>),
    };

    final InMemoryFileSystem fileSystem = InMemoryFileSystem(
      name: "anki-import-${DateTime.now().microsecondsSinceEpoch}",
    );
    final String databasePath = "/collection.anki";
    fileSystem.fileData[databasePath] = Uint8Buffer()
      ..addAll(databaseFile.content as List<int>);

    final CommonSqlite3 runtime = await loadSqliteRuntime();
    runtime.registerVirtualFileSystem(fileSystem, makeDefault: true);
    CommonDatabase? database;
    try {
      database = runtime.open(
        databasePath,
        vfs: fileSystem.name,
        mode: OpenMode.readOnly,
      );
      return _readLessons(database, media);
    } finally {
      database?.close();
      runtime.unregisterVirtualFileSystem(fileSystem);
    }
  }

  static List<ImportedAnkiLesson> _readLessons(
    CommonDatabase database,
    Map<String, Uint8List> media,
  ) {
    final Map<String, dynamic> models =
        jsonDecode(
              database.select("SELECT models FROM col").first["models"]
                  as String,
            )
            as Map<String, dynamic>;
    final Map<String, dynamic> deckMetadata =
        jsonDecode(
              database.select("SELECT decks FROM col").first["decks"] as String,
            )
            as Map<String, dynamic>;
    final Map<int, String> deckNames = {
      for (final entry in deckMetadata.entries)
        int.parse(entry.key):
            (entry.value as Map<String, dynamic>)["name"] as String,
    };
    final Map<int, Map<int, String>> modelFields = {
      for (final entry in models.entries)
        int.parse(entry.key): {
          for (
            int i = 0;
            i < (entry.value as Map<String, dynamic>)["flds"].length;
            i++
          )
            i:
                ((entry.value as Map<String, dynamic>)["flds"][i]
                        as Map<String, dynamic>)["name"]
                    as String,
        },
    };

    final Map<String, List<Map<String, dynamic>>> lessons = {};
    final rows = database.select(
      "SELECT notes.mid, notes.flds, cards.did FROM notes "
      "JOIN cards ON cards.nid = notes.id ORDER BY notes.id",
    );
    final Set<String> seen = {};
    for (final row in rows) {
      final int deckId = row["did"] as int;
      final String deckName = deckNames[deckId] ?? "Anki deck $deckId";
      final String noteKey = "$deckId:${row["mid"]}:${row["flds"]}";
      if (!seen.add(noteKey)) continue;

      final List<String> fieldValues = (row["flds"] as String)
          .split("\u001f")
          .map(_plainText)
          .toList();
      final Map<int, String>? fields = modelFields[row["mid"] as int];
      if (fields == null || fields.length != fieldValues.length) continue;

      final Map<String, String> values = {
        for (final entry in fields.entries)
          _normalizeName(entry.value): fieldValues[entry.key],
      };
      final String? japanese = _pickField(values, const [
        "vocabulary",
        "kanji",
        "japanese",
        "hán tự",
        "expression",
        "word",
        "front",
        "từ vựng",
        "kana",
        "question",
      ]);
      final String? meaning = _pickField(values, const [
        "vietnamese",
        "meaning",
        "translation",
        "definition",
        "back",
        "answer",
        "nghĩa",
      ]);
      if (japanese == null ||
          japanese.isEmpty ||
          meaning == null ||
          meaning.isEmpty) {
        continue;
      }
      final String? kana = _pickField(values, const [
        "kana",
        "reading",
        "furigana",
        "hiragana",
      ]);
      final String? audioName = _firstSound(row["flds"] as String);
      final Uint8List? audio = audioName == null ? null : media[audioName];
      final List<Map<String, dynamic>> words = lessons.putIfAbsent(
        deckName,
        () => <Map<String, dynamic>>[],
      );
      words.add({
        "kanji": japanese,
        "kana": kana?.isNotEmpty == true ? kana : japanese,
        "meaning": meaning,
        if (audio case final Uint8List audioBytes)
          "audio": base64Encode(audioBytes),
        if (audioName != null) "audioName": audioName,
      });
    }

    return [
      for (final entry in lessons.entries)
        if (entry.value.isNotEmpty)
          ImportedAnkiLesson(title: entry.key, words: entry.value),
    ];
  }

  static String _plainText(String html) => html
      .replaceAll(RegExp(r"<br\s*/?>", caseSensitive: false), " ")
      .replaceAll(RegExp(r"</(?:div|p|li)>", caseSensitive: false), " ")
      .replaceAll(RegExp(r"<[^>]*>"), "")
      .replaceAll(RegExp(r"\[sound:[^\]]+\]"), "")
      .replaceAll("&nbsp;", " ")
      .replaceAll("&amp;", "&")
      .replaceAll("&lt;", "<")
      .replaceAll("&gt;", ">")
      .replaceAll("&quot;", '"')
      .replaceAll("&#39;", "'")
      .replaceAll(RegExp(r"\s+"), " ")
      .trim();

  static String _normalizeName(String name) => name
      .toLowerCase()
      .replaceAll(
        RegExp(r"[^a-z0-9\u00c0-\u024f\u3040-\u30ff\u4e00-\u9fff]+"),
        " ",
      )
      .trim();

  static String? _pickField(Map<String, String> values, List<String> terms) {
    for (final term in terms) {
      for (final entry in values.entries) {
        if (entry.key.contains(term.trim()) && entry.value.isNotEmpty) {
          return entry.value;
        }
      }
    }
    return null;
  }

  static String? _firstSound(String value) =>
      RegExp(r"\[sound:([^\]]+)\]").firstMatch(value)?.group(1);
}
