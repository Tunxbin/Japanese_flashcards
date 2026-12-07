import "dart:math";
import "package:flutter/material.dart";
import "package:chiclet/chiclet.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/services/app_localizations.dart";
import "package:hifumi/services/ds_interface.dart";
import "package:hifumi/services/sp_interface.dart";
import "package:hifumi/widgets/archipelago/island_button.dart";

class MultipleChoiceQuizPage extends StatefulWidget {
  final SPInterface st;
  final DSInterface ds;
  final List<LessonNumber> lessons;

  const MultipleChoiceQuizPage({
    Key? key,
    required this.st,
    required this.ds,
    required this.lessons,
  }) : super(key: key);

  @override
  State<MultipleChoiceQuizPage> createState() => _MultipleChoiceQuizPageState();
}

class _MultipleChoiceQuizPageState extends State<MultipleChoiceQuizPage> {
  final Random _random = Random();
  late final List<Word> _words;
  late final bool _endless;
  late final bool _showKana;
  late final int _questionLimit;
  List<Word> _questionQueue = [];
  List<_AnswerOption> _options = [];
  Word? _question;
  bool _questionIsJapanese = true;
  int? _selectedIndex;
  bool _selectedAnswerIsCorrect = false;
  bool _showResults = false;
  int _answeredCount = 0;
  int _correctCount = 0;

  String _meaning(Word word) =>
      word.meaning[widget.st.readLanguage()]?.trim() ?? "";

  String _japanese(Word word) => word.withKanji.trim();

  @override
  void initState() {
    super.initState();
    _endless = widget.st.readMultipleChoiceEndlessMode();
    _showKana = widget.st.readMultipleChoiceShowKana();
    _questionLimit = widget.st.readMultipleChoiceCount();
    _words = widget.ds
        .bakeWordPoolFromLessons(
          widget.lessons,
          pruneEditions: true,
        )
        .where(
          (word) => _meaning(word).isNotEmpty && _japanese(word).isNotEmpty,
        )
        .toList();

    if (_canAskJapanese || _canAskMeaning) {
      _loadQuestion();
    }
  }

  bool get _canAskJapanese =>
      _words
          .map(_meaning)
          .where((answer) => answer.isNotEmpty)
          .toSet()
          .length >=
      4;

  bool get _canAskMeaning =>
      _words
          .map(_japanese)
          .where((answer) => answer.isNotEmpty)
          .toSet()
          .length >=
      4;

  String _answerFor(Word word, {required bool japanese}) =>
      japanese ? _japanese(word) : _meaning(word);

  void _loadQuestion() {
    if (_questionQueue.isEmpty) {
      _questionQueue = List<Word>.of(_words)..shuffle(_random);
    }

    final Word question = _questionQueue.removeLast();
    final List<bool> possibleDirections = [
      if (_canAskJapanese) true,
      if (_canAskMeaning) false,
    ];
    final bool questionIsJapanese =
        possibleDirections[_random.nextInt(possibleDirections.length)];
    final bool answersAreJapanese = !questionIsJapanese;
    final String correctAnswer = _answerFor(
      question,
      japanese: answersAreJapanese,
    );
    final Map<String, Word> distinctAnswers = {};

    for (final Word word in _words) {
      final String answer = _answerFor(word, japanese: answersAreJapanese);
      if (answer.isNotEmpty) {
        distinctAnswers.putIfAbsent(answer, () => word);
      }
    }

    final List<String> distractors =
        distinctAnswers.keys.where((answer) => answer != correctAnswer).toList()
          ..shuffle(_random);
    final List<String> answers = [
      correctAnswer,
      ...distractors.take(3),
    ]..shuffle(_random);

    _question = question;
    _questionIsJapanese = questionIsJapanese;
    _options = [
      for (final String answer in answers)
        _AnswerOption(text: answer, isCorrect: answer == correctAnswer),
    ];
  }

  void _selectAnswer(int index) {
    if (_selectedIndex != null || _question == null) return;

    final bool isCorrect = _options[index].isCorrect;
    widget.st.writeWordScore(_question!.id, isCorrect);

    setState(() {
      _selectedIndex = index;
      _selectedAnswerIsCorrect = isCorrect;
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
      _selectedIndex = null;
      _loadQuestion();
    });
  }

  void _restart() {
    setState(() {
      _questionQueue = [];
      _answeredCount = 0;
      _correctCount = 0;
      _showResults = false;
      _selectedIndex = null;
      _loadQuestion();
    });
  }

  Widget _buildAnswerOption(int index) {
    final _AnswerOption option = _options[index];
    final (
      Color backgroundColor,
      Color borderColor,
      Color textColor,
    ) = switch (index) {
      0 => (
        LightTheme.redLighter,
        LightTheme.red,
        LightTheme.textColor,
      ),
      1 => (
        LightTheme.blueLighter,
        LightTheme.blueLight,
        LightTheme.textColor,
      ),
      2 => (
        LightTheme.orange,
        LightTheme.orangeBorder,
        LightTheme.orangeTextAccent,
      ),
      _ => (
        LightTheme.greenLighter,
        LightTheme.greenBorder,
        LightTheme.textColor,
      ),
    };
    Color answerBackground = backgroundColor;
    Color answerBorder = borderColor;
    Color answerText = textColor;

    if (_selectedIndex != null && option.isCorrect) {
      answerBackground = LightTheme.greenLighter;
      answerBorder = LightTheme.greenBorder;
      answerText = LightTheme.forestGreen;
    } else if (_selectedIndex == index && !option.isCorrect) {
      answerBackground = LightTheme.redLighter;
      answerBorder = LightTheme.red;
      answerText = LightTheme.red;
    }

    return IslandButton(
      key: ValueKey("answer-$index"),
      backgroundColor: answerBackground,
      borderColor: answerBorder,
      onTap: () => _selectAnswer(index),
      smartExpand: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 13.0),
        child: Center(
          child: Text(
            option.text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: answerText,
              fontSize: FontSizes.big,
              fontFamily: _questionIsJapanese ? null : "NotoSansJP",
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_words.isEmpty || (!_canAskJapanese && !_canAskMeaning)) {
      return Scaffold(
        appBar: AppBar(title: Text("Multiple choice".tr(context))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              "Select lessons with at least four distinct answers.".tr(context),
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
              SizedBox(
                width: 240.0,
                child: ChicletAnimatedButton(
                  buttonHeight: 4.0,
                  buttonType: ChicletButtonTypes.roundedRectangle,
                  backgroundColor: LightTheme.blue,
                  foregroundColor: LightTheme.base,
                  buttonColor: LightTheme.blueBorder,
                  onPressed: _restart,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Text(
                      "Try again".tr(context),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: FontSizes.huge,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final Word question = _question!;
    final int displayedQuestion = _answeredCount + 1;
    final String questionText = _questionIsJapanese
        ? _japanese(question)
        : _meaning(question);

    return Scaffold(
      appBar: AppBar(title: Text("Multiple choice".tr(context))),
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
                padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 24.0),
                children: <Widget>[
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 150.0),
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
                    child: _questionIsJapanese
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_showKana &&
                                  question.kana != question.withKanji)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6.0),
                                  child: Text(
                                    question.kana,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: LightTheme.textColorDim,
                                      fontSize: FontSizes.medium,
                                      fontFamily: "NotoSansJP",
                                    ),
                                  ),
                                ),
                              Text(
                                questionText,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: LightTheme.textColor,
                                  fontSize: FontSizes.colossal,
                                  fontFamily: "NotoSansJP",
                                ),
                              ),
                            ],
                          )
                        : Text(
                            questionText,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: LightTheme.textColor,
                              fontSize: FontSizes.colossal,
                            ),
                          ),
                  ),
                  const SizedBox(height: 20.0),
                  GridView.count(
                    crossAxisCount: 2,
                    mainAxisExtent: 100.0,
                    crossAxisSpacing: 12.0,
                    mainAxisSpacing: 12.0,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: List<Widget>.generate(
                      _options.length,
                      _buildAnswerOption,
                    ),
                  ),
                  if (_selectedIndex != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        _selectedAnswerIsCorrect
                            ? "Correct!".tr(context)
                            : "${"Incorrect.".tr(context)} ${"Correct answer:".tr(context)} ${_options.firstWhere((option) => option.isCorrect).text}",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedAnswerIsCorrect
                              ? LightTheme.forestGreen
                              : LightTheme.red,
                          fontSize: FontSizes.big,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (_selectedIndex != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 18.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ChicletAnimatedButton(
                    buttonHeight: 4.0,
                    buttonType: ChicletButtonTypes.roundedRectangle,
                    backgroundColor: LightTheme.blue,
                    foregroundColor: LightTheme.base,
                    buttonColor: LightTheme.blueBorder,
                    onPressed: _nextQuestion,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: Text(
                        !_endless && _answeredCount >= _questionLimit
                            ? "See results".tr(context)
                            : "Next question".tr(context),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: FontSizes.huge,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AnswerOption {
  final String text;
  final bool isCorrect;

  const _AnswerOption({required this.text, required this.isCorrect});
}
