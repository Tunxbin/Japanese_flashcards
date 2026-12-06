enum AppLanguage {
  english("en", "English"),
  vietnamese("vi", "Tiếng Việt");

  const AppLanguage(this.code, this.display);

  final String code;
  final String display;

  factory AppLanguage.fromCode(String? code) => switch (code) {
    "vi" => AppLanguage.vietnamese,
    _ => AppLanguage.english,
  };
}
