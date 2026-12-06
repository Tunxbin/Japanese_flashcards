import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/pages/quiz/quiz_combo_button.dart";

void main() {
  testWidgets("quiz action button adds to the selected deck without Jisho", (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuizComboButton(
            onPrimaryRight: () {},
            onSecondaryRight: () {},
            selectedDeck: Deck.one,
            rightEnabled: true,
            config: ComboButtonConfig.standard,
          ),
        ),
      ),
    );

    expect(find.text("Add to deck"), findsOneWidget);
    expect(find.text(Deck.one.display), findsOneWidget);
    expect(find.text("Jisho"), findsNothing);
  });
}
