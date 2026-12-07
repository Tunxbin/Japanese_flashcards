import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hifumi/pages/home/review_menu/review_menu.dart";
import "package:hifumi/services/sp_interface.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets("review menu supports writing mode and kana preference", (
    tester,
  ) async {
    final settings = SPInterface();
    await settings.init();
    settings.writeDefaults();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ReviewMenu(st: settings)),
        ),
      ),
    );

    await tester.tap(find.text("Writing practice"));
    await tester.pumpAndSettle();
    expect(settings.readReviewWritingMode(), isTrue);
    expect(settings.readReviewMultipleChoice(), isFalse);

    await tester.tap(find.text("Multiple choice"));
    await tester.pumpAndSettle();
    expect(settings.readReviewWritingMode(), isFalse);
    expect(settings.readReviewMultipleChoice(), isTrue);
    expect(find.text("Show kana above kanji"), findsOneWidget);

    await tester.tap(find.byType(SwitchListTile).last);
    await tester.pumpAndSettle();
    expect(settings.readMultipleChoiceShowKana(), isFalse);
  });
}
