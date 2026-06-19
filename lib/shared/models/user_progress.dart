class TopicProgress {
  final String topicId;
  final int readingScore;
  final int writingScore;
  final int listeningScore;
  final int speakingScore;
  final int gameScore;
  final Set<String> learnedVocab;

  const TopicProgress({
    required this.topicId,
    this.readingScore = 0,
    this.writingScore = 0,
    this.listeningScore = 0,
    this.speakingScore = 0,
    this.gameScore = 0,
    this.learnedVocab = const {},
  });

  int get totalScore =>
      readingScore +
      writingScore +
      listeningScore +
      speakingScore +
      gameScore;

  TopicProgress copyWith({
    int? readingScore,
    int? writingScore,
    int? listeningScore,
    int? speakingScore,
    int? gameScore,
    Set<String>? learnedVocab,
  }) {
    return TopicProgress(
      topicId: topicId,
      readingScore: readingScore ?? this.readingScore,
      writingScore: writingScore ?? this.writingScore,
      listeningScore: listeningScore ?? this.listeningScore,
      speakingScore: speakingScore ?? this.speakingScore,
      gameScore: gameScore ?? this.gameScore,
      learnedVocab: learnedVocab ?? this.learnedVocab,
    );
  }

  Map<String, dynamic> toJson() => {
        'topicId': topicId,
        'readingScore': readingScore,
        'writingScore': writingScore,
        'listeningScore': listeningScore,
        'speakingScore': speakingScore,
        'gameScore': gameScore,
        'learnedVocab': learnedVocab.toList(),
      };

  factory TopicProgress.fromJson(Map<String, dynamic> json) => TopicProgress(
        topicId: json['topicId'] as String,
        readingScore: json['readingScore'] as int? ?? 0,
        writingScore: json['writingScore'] as int? ?? 0,
        listeningScore: json['listeningScore'] as int? ?? 0,
        speakingScore: json['speakingScore'] as int? ?? 0,
        gameScore: json['gameScore'] as int? ?? 0,
        learnedVocab:
            ((json['learnedVocab'] as List?)?.cast<String>() ?? const [])
                .toSet(),
      );
}
