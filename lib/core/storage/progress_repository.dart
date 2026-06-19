import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/models/user_progress.dart';

const _boxName = 'progress';

class ProgressRepository {
  ProgressRepository(this._box);
  final Box<String> _box;

  static Future<ProgressRepository> init() async {
    await Hive.initFlutter();
    final box = await Hive.openBox<String>(_boxName);
    return ProgressRepository(box);
  }

  TopicProgress getTopicProgress(String topicId) {
    final raw = _box.get(topicId);
    if (raw == null) return TopicProgress(topicId: topicId);
    try {
      return TopicProgress.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return TopicProgress(topicId: topicId);
    }
  }

  Future<void> saveTopicProgress(TopicProgress progress) async {
    await _box.put(progress.topicId, jsonEncode(progress.toJson()));
  }

  Future<void> markVocabLearned(String topicId, String vocabId) async {
    final current = getTopicProgress(topicId);
    final updated = current.copyWith(
      learnedVocab: {...current.learnedVocab, vocabId},
    );
    await saveTopicProgress(updated);
  }

  Future<void> unmarkVocabLearned(String topicId, String vocabId) async {
    final current = getTopicProgress(topicId);
    final updated = current.copyWith(
      learnedVocab: {...current.learnedVocab}..remove(vocabId),
    );
    await saveTopicProgress(updated);
  }

  Future<void> setSkillScore({
    required String topicId,
    required String skill,
    required int score,
  }) async {
    final current = getTopicProgress(topicId);
    TopicProgress updated;
    switch (skill) {
      case 'reading':
        updated = current.copyWith(readingScore: score);
        break;
      case 'writing':
        updated = current.copyWith(writingScore: score);
        break;
      case 'listening':
        updated = current.copyWith(listeningScore: score);
        break;
      case 'speaking':
        updated = current.copyWith(speakingScore: score);
        break;
      case 'game':
        updated = current.copyWith(gameScore: score);
        break;
      default:
        return;
    }
    await saveTopicProgress(updated);
  }

  int get totalScore {
    int sum = 0;
    for (final k in _box.keys) {
      sum += getTopicProgress(k as String).totalScore;
    }
    return sum;
  }
}

final progressRepositoryProvider = Provider<ProgressRepository>((_) {
  throw UnimplementedError('Override via ProviderScope in main()');
});

final topicProgressProvider =
    StateNotifierProvider.family<TopicProgressNotifier, TopicProgress, String>(
  (ref, topicId) {
    final repo = ref.watch(progressRepositoryProvider);
    return TopicProgressNotifier(repo, topicId);
  },
);

class TopicProgressNotifier extends StateNotifier<TopicProgress> {
  TopicProgressNotifier(this._repo, String topicId)
      : super(_repo.getTopicProgress(topicId));

  final ProgressRepository _repo;

  Future<void> toggleVocab(String vocabId) async {
    if (state.learnedVocab.contains(vocabId)) {
      await _repo.unmarkVocabLearned(state.topicId, vocabId);
    } else {
      await _repo.markVocabLearned(state.topicId, vocabId);
    }
    state = _repo.getTopicProgress(state.topicId);
  }

  Future<void> setSkillScore(String skill, int score) async {
    await _repo.setSkillScore(
      topicId: state.topicId,
      skill: skill,
      score: score,
    );
    state = _repo.getTopicProgress(state.topicId);
  }
}

final totalScoreProvider = Provider<int>((ref) {
  return ref.watch(progressRepositoryProvider).totalScore;
});
