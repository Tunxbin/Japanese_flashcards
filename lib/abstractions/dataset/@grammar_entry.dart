class GrammarEntry {
  final int id;
  final String pattern;
  final String category;
  final String examples;

  const GrammarEntry({
    required this.id,
    required this.pattern,
    required this.category,
    required this.examples,
  });

  factory GrammarEntry.fromJson(Map<String, dynamic> json) {
    return GrammarEntry(
      id: json["id"] as int,
      pattern: json["pattern"] as String,
      category: json["category"] as String,
      examples: json["examples"] as String,
    );
  }
}
