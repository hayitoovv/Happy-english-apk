import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/games/game_types.dart';
import '../../shared/models/topic.dart';
import 'matching_game.dart';
import 'sequence_game.dart';
import 'sort_game.dart';

/// Dispatches to the right mini-game widget based on topic.
class GameScreen extends StatelessWidget {
  const GameScreen({super.key, required this.topic});
  final Topic topic;

  @override
  Widget build(BuildContext context) {
    final type = miniGameTypeFor(topic.id);
    void onBack() => context.pop();
    switch (type) {
      case MiniGameType.matching:
        return MatchingGame(topic: topic, onBack: onBack);
      case MiniGameType.sort:
        return SortGame(topic: topic, onBack: onBack);
      case MiniGameType.sequence:
        return SequenceGame(topic: topic, onBack: onBack);
    }
  }
}
