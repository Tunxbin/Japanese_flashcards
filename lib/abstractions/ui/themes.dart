import "package:flutter/material.dart";
import "package:flutter/services.dart";

/// As you'll see, most of these colors are snatched directly from Duolingo's CSS.
/// At first they were supposed to be placeholders, but I have to admit they look rather good when used together.
///
/// To the folks at Duolingo : please hmu if this isn't fine
final ValueNotifier<bool> appDarkMode = ValueNotifier(false);

void applyAppSystemUiStyle(bool darkMode) {
  final SystemUiOverlayStyle brightness = darkMode
      ? SystemUiOverlayStyle.light
      : SystemUiOverlayStyle.dark;
  SystemChrome.setSystemUIOverlayStyle(
    brightness.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: darkMode
          ? Brightness.light
          : Brightness.dark,
    ),
  );
}

class LightTheme {
  const LightTheme._();

  // dart format off

  /* ---------------------------------- BASE ---------------------------------- */

  static Color get base => _pick(const Color.fromARGB(255, 255, 255, 255), const Color.fromARGB(255, 25, 27, 31)); // Duolingo `snow`
  static Color get baseAccent => _pick(const Color.fromARGB(255, 229, 229, 229), const Color.fromARGB(255, 55, 59, 66)); // Duolingo `swan`
  static Color get lightAccent => _pick(const Color.fromARGB(255, 247, 247, 247), const Color.fromARGB(255, 35, 38, 43)); // Duolingo `polar`
  static const Color darkAccent = Color.fromARGB(255, 138, 138, 138);

  /* ---------------------------------- TEXT ---------------------------------- */

  static Color get textColor => _pick(const Color.fromARGB(255, 75, 75, 75), const Color.fromARGB(255, 235, 237, 240)); // Duolingo `eel`
  static Color get textColorDim => _pick(const Color.fromARGB(255, 119, 119, 119), const Color.fromARGB(255, 190, 195, 202)); // Duolingo `wolf`
  static const Color textColorDimmer = Color.fromARGB(255, 175, 175, 175); // Duolingo `hare`
  static const Color textColorSuperExtraLight   = Color.fromARGB(255, 243, 248, 252); // Homemade. /!\ Bright, use parsimoniously.

  /* ----------------------------- (MAIN) ACCENTS ----------------------------- */

  static const Color green                      = Color.fromARGB(255, 88, 204, 2);    // Duolingo `owl`
  static Color get greenLighter => _pick(const Color.fromARGB(255, 215, 255, 184), const Color.fromARGB(255, 39, 68, 27)); // Duolingo `sea-sponge`
  static const Color greenBorder                = Color.fromARGB(255, 88, 167, 0);    // Duolingo `tree-frog`

  static const Color blue                       = Color.fromARGB(255, 28, 176, 246);  // Duolingo `macaw`
  static const Color blueLight                  = Color.fromARGB(255, 132, 216, 255); // Duolingo `blue-jay`
  static Color get blueLighter => _pick(const Color.fromARGB(255, 221, 244, 255), const Color.fromARGB(255, 23, 54, 68)); // Duolingo `iguana`
  static const Color blueBorder                 = Color.fromARGB(255, 24, 154, 214);  // Duolingo `whale`

  /* ----------------------------- (OTHER) ACCENTS ---------------------------- */

  static const Color red                        = Color.fromARGB(255, 234, 43, 43);   // Duolingo `fire-ant`
  static const Color redLight                   = Color.fromARGB(255, 255, 75, 75);   // Duolingo `cardinal`
  static Color get redLighter => _pick(const Color.fromARGB(255, 255, 178, 178), const Color.fromARGB(255, 74, 37, 39)); // Duolingo `flamingo`

  static const Color orange                     = Color.fromARGB(255, 255, 200, 0);   // Duolingo `bee`
  static const Color orangeBorder               = Color.fromARGB(255, 231, 166, 1);   // Duolingo `camel`
  static const Color orangeTextAccent           = Color.fromARGB(255, 174, 104, 2);   // Duolingo `cowbird`

  static const Color purple                     = Color.fromARGB(255, 206, 130, 255); // Duolingo `beetle`
  static Color get purpleLight => _pick(const Color.fromARGB(255, 240, 218, 255), const Color.fromARGB(255, 61, 43, 74)); // Duolingo, from the SVG XP bottle

  static const Color brownLight                 = Color.fromARGB(255, 224, 140, 19);  // Duolingo, from the SVG december 23 badge

  static Color get blueishGrey => _pick(const Color.fromARGB(255, 243, 241, 248), const Color.fromARGB(255, 40, 38, 48)); // Homemade. Yes it is very slight

  static const Color forestGreen                = Color.fromARGB(255, 1, 134, 106);   // Duolingo, from the SVG august 24 badge
  static const Color forestGreenLight           = Color.fromARGB(255, 0, 181, 147);   // Duolingo, from the SVG august 24 badge
  static const Color forestGreenLighter         = Color.fromARGB(255, 0, 211, 172);   // Duolingo, from the SVG august 24 badge

  // dart format on

  static Color _pick(Color light, Color dark) =>
      appDarkMode.value ? dark : light;
}
