import "package:flutter/material.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/pages/grammar_contents.dart";
import "package:hifumi/pages/home/lesson_grid/colorful_badge.dart";
import "package:hifumi/services/services_barrel.dart";
import "package:hifumi/widgets/archipelago/island_button.dart";

class GrammarTile extends StatelessWidget {
  final DSInterface ds;

  const GrammarTile({
    Key? key,
    required this.ds,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: appDarkMode,
    builder: (context, _, _) => _buildTile(context),
  );

  Widget _buildTile(BuildContext context) {
    final Color baseColor = LightTheme.base;
    void openContents() {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GrammarContents(ds: ds),
        ),
      );
    }

    return IslandButton(
      backgroundColor: baseColor,
      borderColor: LightTheme.baseAccent,
      offset: 4.0,
      onTap: openContents,
      onLongPress: openContents,
      smartExpand: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 11.0),
            child: Text(
              "00",
              style: TextStyle(
                fontSize: 30.0,
                color: LightTheme.textColorDimmer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 14.0),
            child: ColorfulBadge(
              backgroundColorLeft: LightTheme.blueLighter,
              backgroundColorRight: LightTheme.blue,
              childLeft: Text(
                "Grammar".tr(context),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: LightTheme.blue,
                ),
              ),
              childRight: Text(
                "${ds.grammarEntries.length}",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: baseColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
