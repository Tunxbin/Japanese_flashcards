import "dart:math";
import "package:chiclet/chiclet.dart";
import "package:flutter/material.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/services/app_localizations.dart";
import "package:hifumi/services/ds_interface.dart";
import "package:hifumi/services/sp_interface.dart";

class WritingReviewPage extends StatefulWidget {
  final SPInterface st;
  final DSInterface ds;
  final List<LessonNumber> lessons;

  const WritingReviewPage({
    Key? key,
    required this.st,
    required this.ds,
    required this.lessons,
  }) : super(key: key);

  @override
  State<WritingReviewPage> createState() => _WritingReviewPageState();
}

class _WritingReviewPageState extends State<WritingReviewPage> {
  final Random _random = Random();
  final TextEditingController _answerController = TextEditingController();
  late final List<Word> _words;
  late final bool _endless;
  late final int _questionLimit;
  List<Word> _questionQueue = [];
  Word? _question;
  bool _submitted = false;
  bool _answerIsCorrect = false;
  bool _inputError = false;
  bool _showResults = false;
  int _answeredCount = 0;
  int _correctCount = 0;

  String _meaning(Word word) =>
      word.meaning[widget.st.readLanguage()]?.trim() ?? "";

  String _normalizeAnswer(String answer) =>
      answer.trim().replaceAll(RegExp(r"\s+"), "");

  @override
  void initState() {
    super.initState();
    _endless = widget.st.readMultipleChoiceEndlessMode();
    _questionLimit = widget.st.readMultipleChoiceCount();
    _words = widget.ds
        .bakeWordPoolFromLessons(
          widget.lessons,
          pruneEditions: true,
        )
        .where(
          (word) => _meaning(word).isNotEmpty && word.withKanji.isNotEmpty,
        )
        .toList();
    if (_words.isNotEmpty) _loadQuestion();
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  void _loadQuestion() {
    if (_questionQueue.isEmpty) {
      _questionQueue = List<Word>.of(_words)..shuffle(_random);
    }
    _question = _questionQueue.removeLast();
  }

  void _submitAnswer() {
    if (_submitted) return;

    final String answer = _normalizeAnswer(_answerController.text);
    if (answer.isEmpty) {
      setState(() {
        _inputError = true;
      });
      return;
    }

    final Word question = _question!;
    final bool isCorrect =
        answer == _normalizeAnswer(question.withKanji) ||
        answer == _normalizeAnswer(question.kana);
    widget.st.writeWordScore(question.id, isCorrect);

    setState(() {
      _submitted = true;
      _answerIsCorrect = isCorrect;
      _inputError = false;
      _answeredCount += 1;
      if (isCorrect) _correctCount += 1;
    });
  }

  void _nextQuestion() {
    if (!_endless && _answeredCount >= _questionLimit) {
      setState(() {
        _showResults = true;
      });
      return;
    }

    setState(() {
      _answerController.clear();
      _submitted = false;
      _inputError = false;
      _loadQuestion();
    });
  }

  void _restart() {
    setState(() {
      _questionQueue = [];
      _answerController.clear();
      _answeredCount = 0;
      _correctCount = 0;
      _showResults = false;
      _submitted = false;
      _inputError = false;
      _loadQuestion();
    });
  }

  Widget _actionButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ChicletAnimatedButton(
        buttonHeight: 4.0,
        buttonType: ChicletButtonTypes.roundedRectangle,
        backgroundColor: LightTheme.blue,
        foregroundColor: LightTheme.base,
        buttonColor: LightTheme.blueBorder,
        onPressed: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 4.0),
          child: Text(
            label.tr(context),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: FontSizes.huge,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_words.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text("Writing practice".tr(context))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              "Select at least one lesson with vocabulary.".tr(context),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: LightTheme.textColor,
                fontSize: FontSizes.big,
              ),
            ),
          ),
        ),
      );
    }

    if (_showResults) {
      return Scaffold(
        appBar: AppBar(title: Text("Results".tr(context))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  "${"Score".tr(context)}: $_correctCount / $_answeredCount",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: LightTheme.textColor,
                    fontSize: FontSizes.big,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24.0),
                _actionButton(label: "Try again", onPressed: _restart),
              ],
            ),
          ),
        ),
      );
    }

    final Word question = _question!;
    final int displayedQuestion = _answeredCount + 1;

    return Scaffold(
      appBar: AppBar(title: Text("Writing practice".tr(context))),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 0.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    _endless
                        ? "${"Question".tr(context)} $displayedQuestion"
                        : "${"Question".tr(context)} $displayedQuestion / $_questionLimit",
                    style: TextStyle(
                      color: LightTheme.textColorDim,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "${"Correct".tr(context)}: $_correctCount",
                    style: TextStyle(
                      color: LightTheme.forestGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20.0),
                children: <Widget>[
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 180.0),
                    padding: const EdgeInsets.all(24.0),
                    decoration: BoxDecoration(
                      color: LightTheme.blueLighter,
                      border: Border.all(
                        color: LightTheme.blueLight,
                        width: 3.0,
                      ),
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      key: const ValueKey("writing-question"),
                      _meaning(question),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: LightTheme.textColor,
                        fontSize: FontSizes.colossal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24.0),
                  TextField(
                    key: const ValueKey("writing-answer-field"),
                    controller: _answerController,
                    enabled: !_submitted,
                    textAlign: TextAlign.center,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) {
                      if (_inputError) {
                        setState(() {
                          _inputError = false;
                        });
                      }
                    },
                    onSubmitted: (_) => _submitAnswer(),
                    style: TextStyle(
                      color: LightTheme.textColor,
                      fontFamily: "NotoSansJP",
                      fontSize: FontSizes.colossal,
                    ),
                    decoration: InputDecoration(
                      hintText: "Write the Japanese word".tr(context),
                      errorText: _inputError
                          ? "Enter an answer first.".tr(context)
                          : null,
                      filled: true,
                      fillColor: LightTheme.lightAccent,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.0),
                        borderSide: BorderSide(color: LightTheme.baseAccent),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.0),
                        borderSide: BorderSide(color: LightTheme.baseAccent),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.0),
                        borderSide: BorderSide(
                          color: LightTheme.blue,
                          width: 2.0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20.0),
                  if (_submitted)
                    Text(
                      _answerIsCorrect
                          ? "Correct!".tr(context)
                          : "${"Incorrect.".tr(context)} ${"Correct answer:".tr(context)} ${question.withKanji} (${question.kana})",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _answerIsCorrect
                            ? LightTheme.forestGreen
                            : LightTheme.red,
                        fontSize: FontSizes.big,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 18.0),
              child: _actionButton(
                label: _submitted
                    ? !_endless && _answeredCount >= _questionLimit
                          ? "See results"
                          : "Next question"
                    : "Submit answer",
                onPressed: _submitted ? _nextQuestion : _submitAnswer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
