class SyntaxConfig {
  final String language;
  final List<String> keywords;
  final List<String> types;
  final Map<String, String> commentPatterns;
  final Map<String, String> stringPatterns;

  SyntaxConfig({
    required this.language,
    required this.keywords,
    required this.types,
    required this.commentPatterns,
    required this.stringPatterns,
  });

  factory SyntaxConfig.fromJson(Map<String, dynamic> json) {
    return SyntaxConfig(
      language: json['language'],
      keywords: List<String>.from(json['keywords']),
      types: List<String>.from(json['types']),
      commentPatterns: Map<String, String>.from(json['commentPatterns']),
      stringPatterns: Map<String, String>.from(json['stringPatterns']),
    );
  }
}