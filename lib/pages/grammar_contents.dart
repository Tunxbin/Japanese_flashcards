import "package:flutter/material.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/pages/lesson_contents/lesson_contents_header.dart";
import "package:hifumi/services/app_localizations.dart";
import "package:hifumi/services/ds_interface.dart";

class GrammarContents extends StatelessWidget {
  final DSInterface ds;

  const GrammarContents({
    Key? key,
    required this.ds,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LessonContentsHeader(
      lesson: 0,
      title: "Grammar · 00",
      child: Material(
        color: LightTheme.base,
        child: FractionallySizedBox(
          widthFactor: .93,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${ds.grammarEntries.length} ${"grammar entries".tr(context)}",
                  style: TextStyle(
                    color: LightTheme.textColorDim,
                    fontSize: 15.0,
                  ),
                ),
                const SizedBox(height: 12.0),
                for (final entry in ds.grammarEntries)
                  _GrammarEntryCard(entry: entry),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GrammarEntryCard extends StatelessWidget {
  final GrammarEntry entry;

  const _GrammarEntryCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: LightTheme.lightAccent,
        border: Border.all(color: LightTheme.baseAccent),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.pattern,
            style: TextStyle(
              color: LightTheme.textColor,
              fontSize: 18.0,
              fontWeight: FontWeight.bold,
              fontFamily: "Varela Round",
              fontFamilyFallback: ["NotoSansJP"],
            ),
          ),
          if (entry.category.isNotEmpty) ...[
            const SizedBox(height: 6.0),
            Text(
              entry.category,
              style: TextStyle(
                color: LightTheme.blue,
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
                fontFamily: "Varela Round",
                fontFamilyFallback: ["NotoSansJP"],
              ),
            ),
          ],
          const SizedBox(height: 8.0),
          Text(
            entry.examples,
            style: TextStyle(
              color: LightTheme.textColorDim,
              fontSize: 14.0,
              height: 1.5,
              fontFamily: "Varela Round",
              fontFamilyFallback: ["NotoSansJP"],
            ),
          ),
        ],
      ),
    );
  }
}
