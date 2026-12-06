import "package:flutter/material.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/services/sp_interface.dart";
import "package:hifumi/widgets/archipelago/island_container.dart";
import "package:hifumi/pages/home/review_menu/deck_section/deck_selector.dart";
import "package:hifumi/services/app_localizations.dart";

/// Quick settings section to select what deck one wants to use for the next review.
class DeckSection extends StatelessWidget {
  final SPInterface st;

  const DeckSection({
    Key? key,
    required this.st,
  }) : super(key: key);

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
              "Deck".tr(context),
              style: TextStyle(
                color: LightTheme.textColor,
                fontSize: FontSizes.medium,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 10.0,
            ),
            Text.rich(
              TextSpan(
                text: "Deck to use for the review. Tap the ".tr(context),
                style: TextStyle(
                  color: LightTheme.textColor,
                ),
                children: <InlineSpan>[
                  TextSpan(
                    text: "clear button".tr(context),
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: " twice to clear all words from the corresponding deck.".tr(context)),
                ],
              ),
            ),
            const SizedBox(
              height: 20.0,
            ),
            IslandDeckSelector(
              st: st,
              areWeDoingAQuizATM: false,
            ),
          ],
        ),
      ),
    );
  }
}
