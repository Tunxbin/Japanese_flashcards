import "package:hifumi/abstractions/defaults.dart";
import "package:hifumi/abstractions/@data_code.dart";

/// Languages supported for flashcard meanings. This is separate from the app's interface language.
enum DSLanguage with HippityHoppityANumberYouShallBe {
  // `<enum variant>.name` corresponds to ISO 639 language code.
  vi(2, "Tiếng Việt", "Vietnamese");

  const DSLanguage(this.code, this.display, this.displayTranslated);

  // These two are only for display purposes
  final String display;
  final String displayTranslated;

  @override
  final int code;

  factory DSLanguage.fromCode(int code) => switch (code) {
    2 => DSLanguage.vi,
    _ => D.LANGUAGE,
  };
}
