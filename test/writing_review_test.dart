import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/pages/writing_review.dart";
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

  testWidgets("writing review asks for Japanese from a Vietnamese meaning", (
    tester,
  ) async {
    final settings = SPInterface();
    await settings.init();
    settings.writeDefaults();

    await tester.pumpWidget(
      MaterialApp(
        home: WritingReviewPage(
          st: settings,
          ds: dataset,
          lessons: [1],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final question = tester.widget<Text>(
      find.byKey(const ValueKey("writing-question")),
    );
    expect(
      dataset
          .getLessonAllWords(1, pruneEditions: true)
          .any((word) => word.meaning[DSLanguage.vi] == question.data),
      isTrue,
    );

    await tester.enterText(
      find.byKey(const ValueKey("writing-answer-field")),
      "not a Japanese word",
    );
    await tester.tap(find.text("Submit answer"));
    await tester.pumpAndSettle();

    expect(find.textContaining("Incorrect."), findsOneWidget);
    expect(find.text("Next question"), findsOneWidget);
  });
}
