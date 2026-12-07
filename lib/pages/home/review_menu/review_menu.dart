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

enum _ReviewMode { decks, multipleChoice, writing }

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
  late _ReviewMode _reviewMode;

  @override
  void initState() {
    super.initState();
    _reviewMode = widget.st.readReviewWritingMode()
        ? _ReviewMode.writing
        : widget.st.readReviewMultipleChoice()
        ? _ReviewMode.multipleChoice
        : _ReviewMode.decks;
  }

  void _setReviewMode(_ReviewMode mode) {
    widget.st.writeReviewMultipleChoice(mode == _ReviewMode.multipleChoice);
    widget.st.writeReviewWritingMode(mode == _ReviewMode.writing);
    setState(() {
      _reviewMode = mode;
    });
  }

  Widget _modeButton(BuildContext context, _ReviewMode mode, String label) {
    final bool selected = _reviewMode == mode;
    return IslandButton(
      backgroundColor: selected ? LightTheme.blueLighter : LightTheme.base,
      borderColor: selected ? LightTheme.blueLight : LightTheme.baseAccent,
      smartExpand: true,
      onTap: () => _setReviewMode(mode),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 9.0),
        child: Center(
          child: Text(
            label.tr(context),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? LightTheme.blue : LightTheme.textColorDim,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _modeSelector(BuildContext context) {
    final List<Widget> buttons = [
      _modeButton(context, _ReviewMode.decks, "Deck review"),
      _modeButton(context, _ReviewMode.multipleChoice, "Multiple choice"),
      _modeButton(context, _ReviewMode.writing, "Writing practice"),
    ];

    return getEndlessSelectorCompactMode(context)
        ? Column(
            children: [
              for (int i = 0; i < buttons.length; i++) ...[
                if (i > 0) const SizedBox(height: 8.0),
                buttons[i],
              ],
            ],
          )
        : Row(
            children: [
              for (int i = 0; i < buttons.length; i++) ...[
                if (i > 0) const SizedBox(width: 8.0),
                Expanded(child: buttons[i]),
              ],
            ],
          );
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
                _modeSelector(context),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20.0),
        if (_reviewMode != _ReviewMode.decks) ...[
          _QuizPracticeSettingsSection(
            st: widget.st,
            showKanaSetting: _reviewMode == _ReviewMode.multipleChoice,
          ),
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

class _QuizPracticeSettingsSection extends StatefulWidget {
  final SPInterface st;
  final bool showKanaSetting;

  const _QuizPracticeSettingsSection({
    required this.st,
    required this.showKanaSetting,
  });

  @override
  State<_QuizPracticeSettingsSection> createState() =>
      _QuizPracticeSettingsSectionState();
}

class _QuizPracticeSettingsSectionState
    extends State<_QuizPracticeSettingsSection> {
  late bool _endless;
  late bool _showKana;
  late double _questionCount;

  @override
  void initState() {
    super.initState();
    _endless = widget.st.readMultipleChoiceEndlessMode();
    _showKana = widget.st.readMultipleChoiceShowKana();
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

  void _setShowKana(bool value) {
    widget.st.writeMultipleChoiceShowKana(value);
    setState(() {
      _showKana = value;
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
              "Practice settings".tr(context),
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
            Material(
              color: Colors.transparent,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text("Endless mode".tr(context)),
                subtitle: Text("Continue until you exit.".tr(context)),
                value: _endless,
                activeThumbColor: LightTheme.blue,
                onChanged: _setEndless,
              ),
            ),
            if (widget.showKanaSetting)
              Material(
                color: Colors.transparent,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text("Show kana above kanji".tr(context)),
                  subtitle: Text(
                    "Display a kana reading above Japanese prompts.".tr(
                      context,
                    ),
                  ),
                  value: _showKana,
                  activeThumbColor: LightTheme.blue,
                  onChanged: _setShowKana,
                ),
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
