import "package:flutter_test/flutter_test.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/services/ds_interface.dart";
import "package:hifumi/services/sp_interface.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DSInterface dataset;

  setUpAll(() async {
    dataset = DSInterface(
      bookOneEdition: Edition.second,
      bookTwoEdition: Edition.second,
    );
    await dataset.init();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test("loads all 50 Vietnamese lessons and 2249 cards", () {
    expect(dataset.lessonNumbers, hasLength(50));
    final cardCount = dataset.lessonNumbers
        .map((lesson) => dataset.getLessonAllWords(lesson).length)
        .fold<int>(0, (total, count) => total + count);

    expect(cardCount, 2249);
    expect(dataset.getSupportedLanguages, [DSLanguage.vi]);
    expect(dataset.hasRomaji, isFalse);
    expect(dataset.hasHanViet, isTrue);
  });

  test("loads the full grammar deck separately from quiz lessons", () {
    expect(dataset.lessonNumbers, isNot(contains(0)));
    expect(dataset.grammarEntries, hasLength(243));
    expect(
      dataset.grammarEntries.every(
        (entry) => entry.pattern.isNotEmpty && entry.examples.isNotEmpty,
      ),
      isTrue,
    );
    expect(dataset.grammarEntries.first.pattern, contains("N1"));
    expect(dataset.grammarEntries.first.examples, contains("Tôi là sinh viên"));
  });

  test(
    "every card has a Vietnamese meaning and missing APKG meanings are filled",
    () {
      final words = dataset.lessonNumbers.expand(
        (lesson) => dataset.getLessonAllWords(lesson),
      );

      expect(
        words.every((word) => word.meaning[DSLanguage.vi]?.isNotEmpty ?? false),
        isTrue,
      );
      expect(
        dataset
            .getLessonAllWords(6)
            .firstWhere((word) => word.id[1] == 3)
            .meaning[DSLanguage.vi],
        "hút (thuốc)",
      );
      expect(
        dataset
            .getLessonAllWords(6)
            .firstWhere((word) => word.id[1] == 27)
            .meaning[DSLanguage.vi],
        "sữa",
      );
    },
  );

  test("lesson progress matches its mastered-word count", () async {
    final settings = SPInterface();
    await settings.init();
    final words = dataset.getLessonAllWords(1, pruneEditions: true);

    for (var attempt = 0; attempt < D.WORD_SCORE_MAX; attempt++) {
      settings.writeWordScore(words[0].id, true);
    }
    settings.writeWordScore(words[1].id, true);

    final lessonScore = settings.singleLessonScore(dataset, 1);
    expect(lessonScore[0], 1);
    expect(lessonScore[2], 1 / lessonScore[1]);
  });
}
