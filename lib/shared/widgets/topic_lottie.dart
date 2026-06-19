import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// Maps a topic id to its bundled Lottie animation path. Returns null if
/// no animation is available for that topic.
String? lottiePathFor(String topicId) {
  switch (topicId) {
    case 'family':
      return 'assets/lottie/family.json';
    case 'school':
      return 'assets/lottie/school.json';
    case 'daily_routines':
      return 'assets/lottie/daily_routines.json';
    case 'food':
      return 'assets/lottie/food.json';
    case 'house':
      return 'assets/lottie/house.json';
    case 'animals':
      return 'assets/lottie/animals.json';
    case 'weather':
      return 'assets/lottie/weather.json';
    case 'clothes':
      return 'assets/lottie/clothes.json';
    default:
      return null;
  }
}

/// Renders the Lottie animation for a topic. Falls back to the topic's emoji
/// (shown in a large font) if the topic has no bundled animation.
class TopicLottie extends StatelessWidget {
  const TopicLottie({
    super.key,
    required this.topicId,
    required this.fallbackEmoji,
    this.fit = BoxFit.contain,
  });

  final String topicId;
  final String fallbackEmoji;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final path = lottiePathFor(topicId);
    if (path == null) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(fallbackEmoji, style: const TextStyle(fontSize: 64)),
      );
    }
    return Lottie.asset(
      path,
      fit: fit,
      frameRate: FrameRate.max,
      repeat: true,
    );
  }
}
