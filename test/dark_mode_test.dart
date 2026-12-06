import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/services/sp_interface.dart";
import "package:shared_preferences/shared_preferences.dart";

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
}
