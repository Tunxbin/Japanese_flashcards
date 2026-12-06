import "package:flutter/material.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/services/responsive_breakpoints.dart";
import "package:hifumi/services/sp_interface.dart";
import "package:hifumi/services/app_localizations.dart";
import "package:hifumi/widgets/archipelago/archipelago_barrel.dart";
import "package:hifumi/pages/home/review_menu/endless_section.dart";
import "package:hifumi/pages/home/review_menu/review_explanation_section.dart";
import "package:hifumi/pages/home/review_menu/order_section.dart";
import "package:hifumi/pages/home/review_menu/deck_section/deck_section.dart";

/// Quick settings section that can be accessed using the arrow button on the home screen.
class ReviewMenu extends StatefulWidget {
  final SPInterface st;

  const ReviewMenu({
    Key? key,
    required this.st,
  }) : super(key: key);

  @override
  State<ReviewMenu> createState() => _ReviewMenuState();
}

class _ReviewMenuState extends State<ReviewMenu> {
  late bool _multipleChoice;

  @override
  void initState() {
    super.initState();
    _multipleChoice = widget.st.readReviewMultipleChoice();
  }

  void _setReviewMode(bool multipleChoice) {
    widget.st.writeReviewMultipleChoice(multipleChoice);
    setState(() {
      _multipleChoice = multipleChoice;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        const ReviewWhatIsThis(),
        const SizedBox(height: 20.0),
        FlatIslandContainer(
          backgroundColor: LightTheme.base,
          borderColor: LightTheme.baseAccent,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20.0, 20.0, 15.0, 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  "Review mode".tr(context),
                  style: TextStyle(
                    color: LightTheme.textColor,
                    fontSize: FontSizes.medium,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14.0),
                IslandSegmentedSelector(
                  compact: getEndlessSelectorCompactMode(context),
                  leftBackgroundColor: !_multipleChoice
                      ? LightTheme.blueLighter
                      : LightTheme.base,
                  leftBorderColor: !_multipleChoice
                      ? LightTheme.blueLight
                      : LightTheme.baseAccent,
                  rightBackgroundColor: _multipleChoice
                      ? LightTheme.blueLighter
                      : LightTheme.base,
                  rightBorderColor: _multipleChoice
                      ? LightTheme.blueLight
                      : LightTheme.baseAccent,
                  onLeftTapped: () => _setReviewMode(false),
                  onRightTapped: () => _setReviewMode(true),
                  leftChild: Text(
                    "Deck review".tr(context),
                    style: TextStyle(
                      color: !_multipleChoice
                          ? LightTheme.blue
                          : LightTheme.textColorDim,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  rightChild: Text(
                    "Multiple choice".tr(context),
                    style: TextStyle(
                      color: _multipleChoice
                          ? LightTheme.blue
                          : LightTheme.textColorDim,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20.0),
        if (_multipleChoice) ...[
          _MultipleChoiceSettingsSection(st: widget.st),
        ] else ...[
          DeckSection(st: widget.st),
          const SizedBox(height: 20.0),
          EndlessModeSection(st: widget.st),
          const SizedBox(height: 20.0),
          DeckOrderSection(st: widget.st),
        ],
        const SizedBox(height: 10.0),
      ],
    );
  }
}

class _MultipleChoiceSettingsSection extends StatefulWidget {
  final SPInterface st;

  const _MultipleChoiceSettingsSection({required this.st});

  @override
  State<_MultipleChoiceSettingsSection> createState() =>
      _MultipleChoiceSettingsSectionState();
}

class _MultipleChoiceSettingsSectionState
    extends State<_MultipleChoiceSettingsSection> {
  late bool _endless;
  late double _questionCount;

  @override
  void initState() {
    super.initState();
    _endless = widget.st.readMultipleChoiceEndlessMode();
    _questionCount = widget.st.readMultipleChoiceCount().toDouble();
  }

  void _setEndless(bool value) {
    widget.st.writeMultipleChoiceEndlessMode(value);
    setState(() {
      _endless = value;
    });
  }

  void _setQuestionCount(double value) {
    final int count = value.round();
    widget.st.writeMultipleChoiceCount(count);
    setState(() {
      _questionCount = count.toDouble();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FlatIslandContainer(
      backgroundColor: LightTheme.base,
      borderColor: LightTheme.baseAccent,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20.0, 20.0, 15.0, 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              "Multiple-choice settings".tr(context),
              style: TextStyle(
                color: LightTheme.textColor,
                fontSize: FontSizes.medium,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              "Uses the lessons selected on the home screen.".tr(context),
              style: TextStyle(color: LightTheme.textColorDim),
            ),
            const SizedBox(height: 12.0),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text("Endless mode".tr(context)),
              subtitle: Text("Continue until you exit.".tr(context)),
              value: _endless,
              activeThumbColor: LightTheme.blue,
              onChanged: _setEndless,
            ),
            const SizedBox(height: 8.0),
            Text(
              "${"Number of questions".tr(context)}: ${_questionCount.round()}",
              style: TextStyle(
                color: _endless
                    ? LightTheme.textColorDimmer
                    : LightTheme.textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            AbsorbPointer(
              absorbing: _endless,
              child: Slider(
                value: _questionCount,
                min: D.WORD_COUNT_MIN.toDouble(),
                max: D.WORD_COUNT_MAX.toDouble(),
                divisions: 9,
                activeColor: _endless ? LightTheme.baseAccent : LightTheme.blue,
                inactiveColor: LightTheme.baseAccent,
                onChanged: _setQuestionCount,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
