import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/pages/multiple_choice_quiz.dart";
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

  testWidgets("multiple-choice review presents four answers", (tester) async {
    final settings = SPInterface();
    await settings.init();
    settings.writeDefaults();

    await tester.pumpWidget(
      MaterialApp(
        home: MultipleChoiceQuizPage(
          st: settings,
          ds: dataset,
          lessons: [1],
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (var index = 0; index < 4; index++) {
      expect(find.byKey(ValueKey("answer-$index")), findsOneWidget);
    }

    final firstAnswer = tester.getRect(
      find.byKey(const ValueKey("answer-0")),
    );
    final secondAnswer = tester.getRect(
      find.byKey(const ValueKey("answer-1")),
    );
    final thirdAnswer = tester.getRect(
      find.byKey(const ValueKey("answer-2")),
    );
    expect(firstAnswer.left, lessThan(secondAnswer.left));
    expect(firstAnswer.top, closeTo(secondAnswer.top, 0.1));
    expect(thirdAnswer.top, greaterThan(firstAnswer.top));

    await tester.tap(find.byKey(const ValueKey("answer-0")));
    await tester.pumpAndSettle();

    expect(find.text("Next question"), findsOneWidget);
  });
}
