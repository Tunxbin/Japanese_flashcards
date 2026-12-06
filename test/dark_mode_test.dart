import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/pages/home/lesson_grid/grammar_tile.dart";
import "package:hifumi/pages/home/lesson_grid/lesson_tile.dart";
import "package:hifumi/services/ds_interface.dart";
import "package:hifumi/services/sp_interface.dart";
import "package:hifumi/widgets/archipelago/island_button.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DSInterface dataset;

  setUpAll(() async {
    dataset = DSInterface(
      bookOneEdition: Edition.second,
      bookTwoEdition: Edition.second,
    );
    await dataset.init();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    appDarkMode.value = false;
  });

  test("persists dark mode and switches the application palette", () async {
    final settings = SPInterface();
    await settings.init();
    settings.writeDefaults();

    expect(settings.readDarkMode(), isFalse);
    expect(LightTheme.base, Colors.white);

    settings.writeDarkMode(true);

    expect(settings.readDarkMode(), isTrue);
    expect(appDarkMode.value, isTrue);
    expect(LightTheme.base, const Color.fromARGB(255, 25, 27, 31));
  });

  testWidgets("lesson grid tiles rebuild when dark mode changes", (
    tester,
  ) async {
    final settings = SPInterface();
    await settings.init();
    settings.writeDefaults();

    await tester.pumpWidget(
      ValueListenableBuilder<bool>(
        valueListenable: appDarkMode,
        builder: (context, darkMode, child) => MaterialApp(
          theme: ThemeData(
            brightness: darkMode ? Brightness.dark : Brightness.light,
            scaffoldBackgroundColor: LightTheme.base,
          ),
          home: Scaffold(
            body: Column(
              children: [
                SizedBox(
                  height: 100,
                  child: GrammarTile(
                    key: const ValueKey("grammar-tile"),
                    ds: dataset,
                  ),
                ),
                SizedBox(
                  height: 100,
                  child: LessonTile(
                    key: const ValueKey("lesson-tile"),
                    st: settings,
                    ds: dataset,
                    lesson: 1,
                    onTap: (_) {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    Finder tileButton(String key) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(IslandButton),
    );

    expect(
      tester.widget<IslandButton>(tileButton("grammar-tile")).backgroundColor,
      Colors.white,
    );
    expect(
      tester.widget<IslandButton>(tileButton("lesson-tile")).backgroundColor,
      Colors.white,
    );

    appDarkMode.value = true;
    await tester.pump();

    const darkBase = Color.fromARGB(255, 25, 27, 31);
    expect(
      tester.widget<IslandButton>(tileButton("grammar-tile")).backgroundColor,
      darkBase,
    );
    expect(
      tester.widget<IslandButton>(tileButton("lesson-tile")).backgroundColor,
      darkBase,
    );

    appDarkMode.value = false;
    await tester.pump();

    expect(
      tester.widget<IslandButton>(tileButton("grammar-tile")).backgroundColor,
      Colors.white,
    );
    expect(
      tester.widget<IslandButton>(tileButton("lesson-tile")).backgroundColor,
      Colors.white,
    );
  });
}
