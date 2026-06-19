import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/storage/progress_repository.dart';
import '../../shared/models/topic.dart';
import '../../shared/widgets/bounce_tap.dart';
import '../../shared/widgets/floating_emoji.dart';
import '../../shared/widgets/stagger_item.dart';
import '../../shared/widgets/topic_lottie.dart';

class TopicScreen extends ConsumerWidget {
  const TopicScreen({super.key, required this.topic});
  final Topic topic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(topicProgressProvider(topic.id));

    final skills = [
      _Skill(
        label: 'Reading',
        labelUz: 'O\'qish',
        icon: '📖',
        color: const Color(0xFF66BB6A),
        score: progress.readingScore,
        onTap: () => context.push('/topic/${topic.id}/reading'),
      ),
      _Skill(
        label: 'Writing',
        labelUz: 'Yozish',
        icon: '✏️',
        color: const Color(0xFFFFB300),
        score: progress.writingScore,
        onTap: () => context.push('/topic/${topic.id}/writing'),
      ),
      _Skill(
        label: 'Speaking',
        labelUz: 'Gapirish',
        icon: '🎤',
        color: const Color(0xFF42A5F5),
        score: progress.speakingScore,
        onTap: () => context.push('/topic/${topic.id}/speaking'),
      ),
      _Skill(
        label: 'Listening',
        labelUz: 'Tinglash',
        icon: '🎧',
        color: const Color(0xFFAB47BC),
        score: progress.listeningScore,
        onTap: () => context.push('/topic/${topic.id}/listening'),
      ),
      _Skill(
        label: 'Vocabulary',
        labelUz: 'So\'zlar',
        icon: '📚',
        color: const Color(0xFFEC407A),
        progressText:
            '${progress.learnedVocab.length} / ${topic.vocabulary.length}',
        onTap: () => context.push('/topic/${topic.id}/vocabulary'),
      ),
      _Skill(
        label: 'Mini Game',
        labelUz: 'O\'yin',
        icon: '🎮',
        color: const Color(0xFF7CB342),
        score: progress.gameScore,
        onTap: () => context.push('/topic/${topic.id}/game'),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9E6),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TopicHeader(topic: topic, progress: progress),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              itemCount: skills.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => StaggerItem(
                index: i,
                child: _SkillTile(
                  skill: skills[i],
                  phase: i * 0.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicHeader extends StatelessWidget {
  const _TopicHeader({required this.topic, required this.progress});
  final Topic topic;
  final dynamic progress;

  @override
  Widget build(BuildContext context) {
    final vocabLearned = progress.learnedVocab.length as int;
    final vocabTotal = topic.vocabulary.length;
    final sum = (progress.readingScore as int) +
        (progress.writingScore as int) +
        (progress.listeningScore as int) +
        (progress.speakingScore as int) +
        (progress.gameScore as int);
    final avgPercent = (sum / 5).round();

    return ClipPath(
      clipper: _WaveClipper(),
      child: Container(
        padding: const EdgeInsets.only(bottom: 40),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(topic.color, Colors.white, 0.05) ?? topic.color,
              topic.color,
              Color.lerp(topic.color, Colors.black, 0.18) ?? topic.color,
            ],
            stops: const [0, 0.5, 1],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              children: [
                // Top row — back button
                Row(
                  children: [
                    _GlassIconButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => context.pop(),
                    ),
                    const Spacer(),
                  ],
                ),
                const SizedBox(height: 6),
                // Hero: lottie + text side-by-side
                Row(
                  children: [
                    _LottieHeroCard(topic: topic),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            topic.titleUz,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.78),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            topic.title,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.05,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Stat chips
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _StatChip(
                                icon: Icons.auto_stories_rounded,
                                label: '$vocabLearned / $vocabTotal',
                              ),
                              _StatChip(
                                icon: Icons.trending_up_rounded,
                                label: '$avgPercent%',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.2),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1.2,
            ),
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _LottieHeroCard extends StatelessWidget {
  const _LottieHeroCard({required this.topic});
  final Topic topic;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      height: 130,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // Soft inner tint using topic color
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      topic.color.withValues(alpha: 0.1),
                      Colors.white,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(6),
              child: TopicLottie(
                topicId: topic.id,
                fallbackEmoji: topic.emoji,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Gentle wave curve at the bottom of the header.
class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final h = size.height;
    final w = size.width;
    final path = Path()
      ..lineTo(0, h - 30)
      ..quadraticBezierTo(w * 0.25, h, w * 0.5, h - 12)
      ..quadraticBezierTo(w * 0.75, h - 24, w, h - 6)
      ..lineTo(w, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _Skill {
  final String label;
  final String labelUz;
  final String icon;
  final Color color;
  final int? score;
  final String? progressText;
  final VoidCallback onTap;

  const _Skill({
    required this.label,
    required this.labelUz,
    required this.icon,
    required this.color,
    required this.onTap,
    this.score,
    this.progressText,
  });
}

class _SkillTile extends StatelessWidget {
  const _SkillTile({required this.skill, required this.phase});
  final _Skill skill;
  final double phase;

  @override
  Widget build(BuildContext context) {
    return BounceTap(
      onTap: skill.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: skill.color.withValues(alpha: 0.18),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      skill.color.withValues(alpha: 0.25),
                      skill.color.withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Center(
                  child: FloatingEmoji(
                    emoji: skill.icon,
                    size: 34,
                    amplitude: 3,
                    phase: phase,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      skill.label,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      skill.labelUz,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              if (skill.progressText != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: skill.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    skill.progressText!,
                    style: TextStyle(
                      fontSize: 14,
                      color: skill.color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                )
              else if (skill.score != null && skill.score! > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: skill.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${skill.score}⭐',
                    style: TextStyle(
                      color: skill.color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                )
              else
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: skill.color.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: skill.color,
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
