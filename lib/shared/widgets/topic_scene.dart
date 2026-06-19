import 'package:flutter/material.dart';
import 'floating_emoji.dart';
import 'sparkle.dart';

/// A themed illustration-like scene for each topic. Instead of a single emoji
/// in a circle (sticker look), renders a main emoji plus several supporting
/// emojis positioned like a tiny scene, with a soft inner glow.
class TopicScene extends StatelessWidget {
  const TopicScene({
    super.key,
    required this.topicId,
    required this.mainEmoji,
    required this.color,
    this.mainSize = 78,
    this.phaseOffset = 0,
  });

  final String topicId;
  final String mainEmoji;
  final Color color;
  final double mainSize;
  final double phaseOffset;

  @override
  Widget build(BuildContext context) {
    final supporting = _supportingEmojisFor(topicId);

    return LayoutBuilder(
      builder: (_, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            // soft inner glow behind main emoji
            Positioned(
              left: w / 2 - 55,
              top: h / 2 - 55,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.35),
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            // supporting emojis in corners
            if (supporting.isNotEmpty)
              Positioned(
                left: 4,
                top: 8,
                child: FloatingEmoji(
                  emoji: supporting[0],
                  size: 28,
                  amplitude: 4,
                  phase: phaseOffset + 0.2,
                ),
              ),
            if (supporting.length >= 2)
              Positioned(
                right: 4,
                top: 18,
                child: FloatingEmoji(
                  emoji: supporting[1],
                  size: 26,
                  amplitude: 4,
                  phase: phaseOffset + 0.5,
                ),
              ),
            if (supporting.length >= 3)
              Positioned(
                right: 10,
                bottom: 4,
                child: FloatingEmoji(
                  emoji: supporting[2],
                  size: 24,
                  amplitude: 3,
                  phase: phaseOffset + 0.8,
                ),
              ),
            // sparkles around
            Positioned(
              left: 30,
              bottom: 10,
              child: Sparkle(
                size: 12,
                color: Colors.white.withValues(alpha: 0.9),
                phase: phaseOffset + 0.1,
              ),
            ),
            Positioned(
              left: 10,
              top: h / 2,
              child: Sparkle(
                size: 9,
                color: Colors.white.withValues(alpha: 0.85),
                phase: phaseOffset + 0.6,
              ),
            ),
            // main emoji centered
            Center(
              child: FloatingEmoji(
                emoji: mainEmoji,
                size: mainSize,
                amplitude: 6,
                phase: phaseOffset,
              ),
            ),
          ],
        );
      },
    );
  }
}

List<String> _supportingEmojisFor(String topicId) {
  switch (topicId) {
    case 'family':
      return ['👩', '👧', '👦'];
    case 'school':
      return ['📚', '✏️', '🎒'];
    case 'daily_routines':
      return ['🌅', '🌙', '🏃'];
    case 'food':
      return ['🥛', '🍞', '🍪'];
    case 'house':
      return ['🌳', '☀️', '🌻'];
    case 'animals':
      return ['🐱', '🐰', '🦁'];
    case 'weather':
      return ['☁️', '🌈', '❄️'];
    case 'clothes':
      return ['👟', '🧢', '🧦'];
    default:
      return [];
  }
}
