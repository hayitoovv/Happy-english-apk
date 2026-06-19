class VocabItem {
  final String english;
  final String uzbek;
  final String emoji;
  final String? example;

  const VocabItem({
    required this.english,
    required this.uzbek,
    required this.emoji,
    this.example,
  });

  String get id => english.toLowerCase();
}
