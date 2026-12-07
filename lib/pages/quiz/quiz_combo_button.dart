import "package:flutter/material.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/services/responsive_breakpoints.dart";
import "package:hifumi/services/app_localizations.dart";
import "package:chiclet/chiclet.dart";

enum ComboButtonConfig {
  standard,
  standardWithoutDeckSelector,
}

/// Positions the deck action beneath the flashcard.
class _Scaffold extends StatelessWidget {
  final Widget leftButton;
  final Widget rightButton;

  const _Scaffold({
    Key? key,
    required this.leftButton,
    required this.rightButton,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final int buttonsFlex = getComboButtonScaffoldFlex(context) ? 10 : 3;

    return Row(
      children: <Widget>[
        Expanded(
          flex: 1,
          child: Container(),
        ),
        Expanded(
          flex: buttonsFlex,
          child: this.leftButton,
        ),
        Expanded(
          flex: getHomeComboButtonCompactMode(context) ? 2 : 3,
          child: Container(),
        ),
        Expanded(
          flex: buttonsFlex,
          child: this.rightButton,
        ),
        Expanded(
          flex: 1,
          child: Container(),
        ),
      ],
    );
  }
}

/// The combo button shown during a quiz (under the card pile).
class QuizComboButton extends StatelessWidget {
  final Function onPrimaryLeft;
  final Function onPrimaryRight;
  final Function onSecondaryRight;
  final Deck selectedDeck;
  final bool rightEnabled;
  final ComboButtonConfig config;

  const QuizComboButton({
    Key? key,
    required this.onPrimaryLeft,
    required this.onPrimaryRight,
    required this.onSecondaryRight,
    required this.selectedDeck,
    required this.rightEnabled,
    required this.config,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String textRight = rightEnabled
        ? "Add to deck".tr(context)
        : "Remove from deck".tr(context);

    return FractionallySizedBox(
      widthFactor: .91,
      child: _Scaffold(
        leftButton: ChicletAnimatedButton(
          buttonHeight: 4.0,
          buttonType: ChicletButtonTypes.roundedRectangle,
          backgroundColor: LightTheme.forestGreenLight,
          foregroundColor: LightTheme.base,
          buttonColor: LightTheme.forestGreen,
          onPressed: () => this.onPrimaryLeft.call(),
          child: Text(
            "Mazii".tr(context),
            style: const TextStyle(
              fontSize: FontSizes.huge,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        rightButton: (config == ComboButtonConfig.standardWithoutDeckSelector)
            ? ChicletAnimatedButton(
                buttonHeight: 4.0,
                buttonType: ChicletButtonTypes.roundedRectangle,
                backgroundColor: (rightEnabled)
                    ? LightTheme.orange
                    : LightTheme.redLight,
                foregroundColor: (rightEnabled)
                    ? LightTheme.orangeTextAccent
                    : LightTheme.base,
                buttonColor: (rightEnabled)
                    ? LightTheme.orangeBorder
                    : LightTheme.red,
                onPressed: () => this.onPrimaryRight.call(),
                child: Text(
                  textRight,
                  style: const TextStyle(
                    fontSize: FontSizes.huge,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : ChicletSegmentedButton(
                buttonHeight: 4.0,
                backgroundColor: (rightEnabled)
                    ? LightTheme.orange
                    : LightTheme.redLight,
                foregroundColor: (rightEnabled)
                    ? LightTheme.orangeTextAccent
                    : LightTheme.base,
                buttonColor: (rightEnabled)
                    ? LightTheme.orangeBorder
                    : LightTheme.red,
                children: [
                  Expanded(
                    child: ChicletButtonSegment(
                      onPressed: () => this.onPrimaryRight.call(),
                      child: Text(
                        textRight,
                        style: const TextStyle(
                          fontSize: FontSizes.huge,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  ChicletButtonSegment(
                    onPressed: () => this.onSecondaryRight.call(),
                    padding: EdgeInsets.only(right: 3.5),
                    child: Text(
                      this.selectedDeck.display.tr(context),
                      style: const TextStyle(
                        fontSize: FontSizes.huge,
                        fontWeight: FontWeight.normal,
                        fontFamily: "NotoEmoji",
                        fontFamilyFallback: ["Varela Round"],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
