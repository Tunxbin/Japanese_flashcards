import "package:flutter/material.dart";
import "package:flutter_localizations/flutter_localizations.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hifumi/abstractions/app_language.dart";
import "package:hifumi/abstractions/dataset/@ds_language.dart";
import "package:hifumi/services/app_localizations.dart";

const List<LocalizationsDelegate<dynamic>> _localizationsDelegates = [
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

void main() {
  testWidgets("Vietnamese locale translates fixed and dynamic labels", (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale("vi"),
        supportedLocales: const [Locale("en"), Locale("vi")],
        localizationsDelegates: _localizationsDelegates,
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                Text("Settings".tr(context)),
                Text("Deck test cleared successfully".tr(context)),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text("Cài đặt"), findsOneWidget);
    expect(find.text("Đã xóa bộ thẻ test"), findsOneWidget);
  });

  testWidgets("English locale keeps source labels", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale("en"),
        supportedLocales: const [Locale("en"), Locale("vi")],
        localizationsDelegates: _localizationsDelegates,
        home: Builder(
          builder: (context) => Scaffold(
            body: Text("Settings".tr(context)),
          ),
        ),
      ),
    );

    expect(find.text("Settings"), findsOneWidget);
  });

  test("French is no longer an available flashcard language", () {
    expect(DSLanguage.values, [DSLanguage.vi]);
  });

  test("legacy English card-language preference falls back to Vietnamese", () {
    expect(DSLanguage.fromCode(1), DSLanguage.vi);
  });

  test("unknown stored interface language falls back to English", () {
    expect(AppLanguage.fromCode("fr"), AppLanguage.english);
  });
}
