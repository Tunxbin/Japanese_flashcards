import "package:flutter/material.dart";
import "package:flutter_localizations/flutter_localizations.dart";
import "package:hifumi/abstractions/abstractions_barrel.dart"
    show AppInfo, LightTheme, FontSizes, LessonNumber, appDarkMode;
import "package:hifumi/services/services_barrel.dart"
    show SPInterface, DSInterface, appLocale;
import "package:hifumi/pages/pages_barrel.dart";

final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

ThemeData _buildAppTheme(Brightness brightness) => ThemeData(
  fontFamily: "Varela Round",
  brightness: brightness,
  scaffoldBackgroundColor: LightTheme.base,
  pageTransitionsTheme: PageTransitionsTheme(
    builders: {
      for (final platform in TargetPlatform.values)
        platform: const ZoomPageTransitionsBuilder(),
    },
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      padding: EdgeInsets.zero,
      textStyle: const TextStyle(fontFamily: "Varela Round"),
    ),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: LightTheme.base,
    titleTextStyle: TextStyle(
      color: LightTheme.textColorDim,
      fontWeight: FontWeight.bold,
      fontSize: FontSizes.colossal,
      fontFamily: "Varela Round",
    ),
    centerTitle: true,
    elevation: 0,
  ),
  cardColor: LightTheme.base,
);

/// Hello there ! Looks like you've decided to read through the code for this app, so let me be your guide on this journey.
/// It will be unpleasant at times, but worry not, I'll be there to perplex you even further. You're welcome (:
void main() => runApp(
  ValueListenableBuilder<Locale>(
    valueListenable: appLocale,
    builder: (context, locale, child) => MaterialApp(
      navigatorKey: _navigatorKey,
      locale: locale,
      supportedLocales: const [Locale("en"), Locale("vi")],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      title: AppInfo.name,
      theme: _buildAppTheme(Brightness.light),
      builder: (context, child) => ValueListenableBuilder<bool>(
        valueListenable: appDarkMode,
        child: child,
        builder: (context, darkMode, child) => Theme(
          data: _buildAppTheme(
            darkMode ? Brightness.dark : Brightness.light,
          ),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      initialRoute: "/",
      onGenerateRoute: (settings) {
        // Spinning up a page without having loaded data BAD >:(    must load instead
        if (settings.arguments is! Map ||
            (settings.arguments as Map)["st"] == null ||
            (settings.arguments as Map)["ds"] == null) {
          return MaterialPageRoute(builder: (context) => const Loading());
        }

        /// Homemade routing, with the added benefit of disabling URL navigation in web.
        ///
        ///   \bugs
        /// (escaping bugs for extra good luck)
        /// (yes, we're doing dad jokes here)
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (context) => const Loading());
          case '/onboarding':
            return MaterialPageRoute(
              builder: (context) => OnboardingPage(
                st: (settings.arguments as Map)["st"] as SPInterface,
                ds: (settings.arguments as Map)["ds"] as DSInterface,
              ),
            );
          case '/home':
            return MaterialPageRoute(
              builder: (context) => Home(
                st: (settings.arguments as Map)["st"] as SPInterface,
                ds: (settings.arguments as Map)["ds"] as DSInterface,
              ),
            );
          case '/quiz':
            return MaterialPageRoute(
              builder: (context) => QuizPage(
                st: (settings.arguments as Map)["st"] as SPInterface,
                ds: (settings.arguments as Map)["ds"] as DSInterface,
                review: (settings.arguments as Map)["review"] as bool,
              ),
            );
          case '/multiple-choice':
            return MaterialPageRoute(
              builder: (context) => MultipleChoiceQuizPage(
                st: (settings.arguments as Map)["st"] as SPInterface,
                ds: (settings.arguments as Map)["ds"] as DSInterface,
                lessons:
                    (settings.arguments as Map)["lessons"]
                        as List<LessonNumber>,
              ),
            );
          case '/writing-review':
            return MaterialPageRoute(
              builder: (context) => WritingReviewPage(
                st: (settings.arguments as Map)["st"] as SPInterface,
                ds: (settings.arguments as Map)["ds"] as DSInterface,
                lessons:
                    (settings.arguments as Map)["lessons"]
                        as List<LessonNumber>,
              ),
            );
          case '/settings':
            return MaterialPageRoute(
              builder: (context) => Settings(
                st: (settings.arguments as Map)["st"] as SPInterface,
                ds: (settings.arguments as Map)["ds"] as DSInterface,
              ),
              // This page may be dismissed by pressing `Esc`
              // See https://github.com/flutter/flutter/issues/132138
              barrierDismissible: true,
            );
          default:
            return MaterialPageRoute(builder: (context) => const Loading());
        }
      },
    ),
  ),
);
