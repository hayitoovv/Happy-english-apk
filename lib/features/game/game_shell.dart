import 'package:flutter/material.dart';

import '../../shared/models/topic.dart';
import '../../shared/widgets/bounce_tap.dart';
import '../../shared/widgets/celebration_overlay.dart';
import '../../shared/widgets/floating_emoji.dart';
import '../../shared/widgets/sparkle.dart';
import '../../shared/widgets/stagger_item.dart';

/// Wrapper scaffold used by every mini-game: gradient background,
/// topbar, celebration overlay. The body is whatever the game provides.
class GameShell extends StatelessWidget {
  const GameShell({
    super.key,
    required this.topic,
    required this.onBack,
    required this.body,
    required this.burstTrigger,
  });

  final Topic topic;
  final VoidCallback onBack;
  final Widget body;
  final int burstTrigger;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              topic.color.withValues(alpha: 0.18),
              const Color(0xFFFFF9E6),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                children: [
                  _TopBar(topic: topic, onBack: onBack),
                  Expanded(child: body),
                ],
              ),
              CelebrationBurst(trigger: burstTrigger),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.topic, required this.onBack});
  final Topic topic;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      child: Row(
        children: [
          IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)),
          const SizedBox(width: 4),
          const Text('🎮', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Game · O\'yin',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        color: topic.color,
                      ),
                ),
                Text(
                  topic.title,
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ],
            ),
          ),
          FloatingEmoji(emoji: topic.emoji, size: 26, amplitude: 3),
        ],
      ),
    );
  }
}

/// Shared intro card used by every game.
class GameIntroCard extends StatelessWidget {
  const GameIntroCard({
    super.key,
    required this.topic,
    required this.emoji,
    required this.title,
    required this.description,
    required this.rules,
    required this.onStart,
  });

  final Topic topic;
  final String emoji;
  final String title;
  final String description;
  final List<String> rules;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StaggerItem(
            index: 0,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    topic.color,
                    Color.lerp(topic.color, Colors.white, 0.25) ?? topic.color,
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: topic.color.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -8,
                    right: -8,
                    child: Sparkle(
                      size: 22,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  Positioned(
                    top: 24,
                    right: 30,
                    child: Sparkle(
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.75),
                      phase: 0.4,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(emoji, style: const TextStyle(fontSize: 32)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        description,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          StaggerItem(
            index: 1,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text('💡', style: TextStyle(fontSize: 22)),
                      SizedBox(width: 8),
                      Text(
                        'Qoidalar',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < rules.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${i + 1}.',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.orange)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              rules[i],
                              style: const TextStyle(
                                  fontSize: 14, height: 1.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          StaggerItem(
            index: 2,
            child: BounceTap(
              onTap: onStart,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      topic.color,
                      Color.lerp(topic.color, Colors.black, 0.08) ??
                          topic.color,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: topic.color.withValues(alpha: 0.4),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('🚀', style: TextStyle(fontSize: 24)),
                    SizedBox(width: 10),
                    Text(
                      'Boshlash',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared result card used by every game.
class GameResultCard extends StatelessWidget {
  const GameResultCard({
    super.key,
    required this.topic,
    required this.score,
    required this.stats,
    required this.onPlayAgain,
    required this.onDone,
  });

  final Topic topic;
  final int score;
  final List<GameStat> stats;
  final VoidCallback onPlayAgain;
  final VoidCallback onDone;

  int get _stars {
    if (score >= 90) return 3;
    if (score >= 70) return 2;
    if (score >= 40) return 1;
    return 0;
  }

  String get _message {
    if (score >= 90) return 'Mukammal! 🎉';
    if (score >= 70) return 'Ajoyib!';
    if (score >= 40) return 'Yaxshi, yana urinib ko\'ring';
    return 'Tezroq va aniqroq bajaring';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 20),
      child: Column(
        children: [
          StaggerItem(
            index: 0,
            child: Text(
              _stars == 3 ? '🏆' : (_stars >= 1 ? '⭐' : '💪'),
              style: const TextStyle(fontSize: 80),
            ),
          ),
          const SizedBox(height: 10),
          StaggerItem(
            index: 1,
            child: Text(
              _message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: topic.color,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          const SizedBox(height: 20),
          StaggerItem(
            index: 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final filled = i < _stars;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    filled ? Icons.star_rounded : Icons.star_outline_rounded,
                    color:
                        filled ? Colors.amber.shade600 : Colors.grey.shade400,
                    size: 60,
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 20),
          StaggerItem(
            index: 3,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: topic.color.withValues(alpha: 0.15),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    '$score',
                    style: TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      color: topic.color,
                    ),
                  ),
                  Text(
                    'ball',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black.withValues(alpha: 0.6),
                    ),
                  ),
                  if (stats.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: stats.map((s) => _StatView(stat: s)).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          StaggerItem(
            index: 4,
            child: Row(
              children: [
                Expanded(
                  child: BounceTap(
                    onTap: onDone,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: topic.color.withValues(alpha: 0.5),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_rounded, color: topic.color),
                          const SizedBox(width: 8),
                          Text(
                            'Tugatish',
                            style: TextStyle(
                              color: topic.color,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: BounceTap(
                    onTap: onPlayAgain,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            topic.color,
                            Color.lerp(topic.color, Colors.black, 0.08) ??
                                topic.color,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: topic.color.withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.refresh_rounded, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'Yana o\'ynash',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GameStat {
  final String emoji;
  final String label;
  final String value;

  const GameStat({
    required this.emoji,
    required this.label,
    required this.value,
  });
}

class _StatView extends StatelessWidget {
  const _StatView({required this.stat});
  final GameStat stat;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(stat.emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(
          stat.value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        Text(
          stat.label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.black.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}
