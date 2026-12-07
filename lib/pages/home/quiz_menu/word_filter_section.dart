import "package:flutter/material.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/services/services_barrel.dart";
import "package:hifumi/widgets/archipelago/archipelago_barrel.dart";

/// Used only when the [IslandContainer] isn't in compact mode.
/// Otherwise, because of [smartExpand] and containers forcing tight constraints, this will be disregarded.
const double _FILTER_BUTTON_WIDTH = 180.0;

/// Quick settings section to select the filter to use when drawing words for a quiz.
class WordFilterSection extends StatefulWidget {
  final SPInterface st;

  const WordFilterSection({
    Key? key,
    required this.st,
  }) : super(key: key);

  @override
  State<WordFilterSection> createState() => _WordFilterSectionState();
}

class _WordFilterSectionState extends State<WordFilterSection> {
  late QuizWordFilter _selectedFilter;

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.st.readQuizFilter();
  }

  @override
  Widget build(BuildContext context) {
    return FlatIslandContainer(
      backgroundColor: LightTheme.base,
      borderColor: LightTheme.baseAccent,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20.0, 20.0, 15.0, 30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              "Filtering".tr(context),
              style: TextStyle(
                color: LightTheme.textColor,
                fontSize: FontSizes.medium,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 10.0,
            ),
            Text(
              "Filter to apply when drawing words.".tr(context),
              style: TextStyle(
                color: LightTheme.textColorDim,
                fontSize: FontSizes.base,
              ),
            ),
            const SizedBox(
              height: 20.0,
            ),
            IslandSegmentedSelector(
              leftBackgroundColor: _selectedFilter == QuizWordFilter.none
                  ? LightTheme.blueLighter
                  : LightTheme.base,
              leftBorderColor: _selectedFilter == QuizWordFilter.none
                  ? LightTheme.blueLight
                  : LightTheme.baseAccent,
              rightBackgroundColor: _selectedFilter == QuizWordFilter.mastered
                  ? LightTheme.blueLighter
                  : LightTheme.base,
              rightBorderColor: _selectedFilter == QuizWordFilter.mastered
                  ? LightTheme.blueLight
                  : LightTheme.baseAccent,
              compact: getQuizSegmentedSelectorCompactMode(context),
              onLeftTapped: () {
                widget.st.writeQuizFilter(QuizWordFilter.none);
                setState(() {
                  _selectedFilter = QuizWordFilter.none;
                });
              },
              onRightTapped: () {
                widget.st.writeQuizFilter(QuizWordFilter.mastered);
                setState(() {
                  _selectedFilter = QuizWordFilter.mastered;
                });
              },
              leftChild: Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 10.0),
                child: SizedBox(
                  width: _FILTER_BUTTON_WIDTH,
                  child: Column(
                    children: <Widget>[
                      Text(
                        "None".tr(context),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedFilter == QuizWordFilter.none
                              ? LightTheme.blue
                              : LightTheme.textColorDim,
                          fontSize: FontSizes.big,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(
                        height: 10.0,
                      ),
                      Text(
                        "Include all words".tr(context),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedFilter == QuizWordFilter.none
                              ? LightTheme.blue
                              : LightTheme.textColorDimmer,
                          fontSize: FontSizes.base,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              rightChild: Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 10.0),
                child: SizedBox(
                  width: _FILTER_BUTTON_WIDTH,
                  child: Column(
                    children: <Widget>[
                      Text(
                        "Mastered".tr(context),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedFilter == QuizWordFilter.mastered
                              ? LightTheme.blue
                              : LightTheme.textColorDim,
                          fontSize: FontSizes.big,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(
                        height: 10.0,
                      ),
                      Text(
                        "Exclude mastered words".tr(context),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _selectedFilter == QuizWordFilter.mastered
                              ? LightTheme.blue
                              : LightTheme.textColorDimmer,
                          fontSize: FontSizes.base,
                        ),
                      ),
                    ],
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
