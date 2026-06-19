enum MiniGameType { matching, sort, sequence }

class SortCategory {
  final String id;
  final String label;
  final String labelUz;
  final String emoji;

  const SortCategory({
    required this.id,
    required this.label,
    required this.labelUz,
    required this.emoji,
  });
}

class SortItem {
  final String english;
  final String emoji;
  final String correctCategory;

  const SortItem({
    required this.english,
    required this.emoji,
    required this.correctCategory,
  });

  String get id => english.toLowerCase();
}

class SortGameData {
  final String title;
  final String titleUz;
  final List<SortCategory> categories;
  final List<SortItem> items;

  const SortGameData({
    required this.title,
    required this.titleUz,
    required this.categories,
    required this.items,
  });
}

class SequenceItem {
  final int order;
  final String english;
  final String uzbek;
  final String emoji;

  const SequenceItem({
    required this.order,
    required this.english,
    required this.uzbek,
    required this.emoji,
  });

  String get id => english.toLowerCase();
}

class SequenceGameData {
  final String title;
  final String titleUz;
  final List<SequenceItem> items;

  const SequenceGameData({
    required this.title,
    required this.titleUz,
    required this.items,
  });
}

MiniGameType miniGameTypeFor(String topicId) {
  switch (topicId) {
    case 'school':
    case 'house':
      return MiniGameType.sort;
    case 'daily_routines':
      return MiniGameType.sequence;
    case 'family':
    case 'food':
    case 'animals':
    case 'weather':
    case 'clothes':
    default:
      return MiniGameType.matching;
  }
}
