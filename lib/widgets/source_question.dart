class SourceQuestion {
  const SourceQuestion({
    required this.id,
    required this.prompt,
    required this.choices,
    required this.answer,
    this.category = '',
    this.categoryTranslations,
  });

  final String id;
  final Map<String, String> prompt;
  final List<Map<String, String>> choices;
  final int answer;
  final String category;
  final Map<String, String>? categoryTranslations;

  String categoryFor(String language) =>
      categoryTranslations?[language] ?? category;

  String question(String language) => prompt[language] ?? prompt['en']!;

  String choice(int index, String language) =>
      choices[index][language] ?? choices[index]['en']!;
}
