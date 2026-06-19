import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';

import '../../core/storage/progress_repository.dart';
import '../../shared/models/topic.dart';
import '../../shared/models/vocab_item.dart';
import '../../shared/widgets/bounce_tap.dart';
import '../../shared/widgets/celebration_overlay.dart';
import '../../shared/widgets/floating_emoji.dart';
import '../../shared/widgets/sparkle.dart';

class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key, required this.topic});
  final Topic topic;

  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen> {
  late final PageController _controller;
  late final FlutterTts _tts;
  int _currentIndex = 0;
  int _burstTrigger = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.88);
    _tts = FlutterTts();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.45);
  }

  @override
  void dispose() {
    _controller.dispose();
    _tts.stop();
    super.dispose();
  }

  Future<void> _speak(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  void _toggleLearned(VocabItem item) {
    final wasLearned = ref
        .read(topicProgressProvider(widget.topic.id))
        .learnedVocab
        .contains(item.id);
    ref
        .read(topicProgressProvider(widget.topic.id).notifier)
        .toggleVocab(item.id);
    if (!wasLearned) {
      setState(() => _burstTrigger++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topic = widget.topic;
    final progress = ref.watch(topicProgressProvider(topic.id));
    final total = topic.vocabulary.length;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              topic.color.withValues(alpha: 0.12),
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
                  _Header(
                    topic: topic,
                    currentIndex: _currentIndex,
                    total: total,
                    learned: progress.learnedVocab.length,
                    onBack: () => context.pop(),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      onPageChanged: (i) =>
                          setState(() => _currentIndex = i),
                      itemCount: total,
                      itemBuilder: (_, i) {
                        final item = topic.vocabulary[i];
                        final isLearned =
                            progress.learnedVocab.contains(item.id);
                        return _Flashcard(
                          item: item,
                          color: topic.color,
                          isLearned: isLearned,
                          onSpeak: () => _speak(item.english),
                          onToggle: () => _toggleLearned(item),
                          active: _currentIndex == i,
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    child: Row(
                      children: [
                        _NavBtn(
                          icon: Icons.chevron_left,
                          color: topic.color,
                          onPressed: _currentIndex > 0
                              ? () => _controller.previousPage(
                                    duration:
                                        const Duration(milliseconds: 320),
                                    curve: Curves.easeOutCubic,
                                  )
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: total == 0
                                  ? 0
                                  : (_currentIndex + 1) / total,
                              minHeight: 12,
                              backgroundColor:
                                  topic.color.withValues(alpha: 0.2),
                              valueColor:
                                  AlwaysStoppedAnimation(topic.color),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _NavBtn(
                          icon: Icons.chevron_right,
                          color: topic.color,
                          onPressed: _currentIndex < total - 1
                              ? () => _controller.nextPage(
                                    duration:
                                        const Duration(milliseconds: 320),
                                    curve: Curves.easeOutCubic,
                                  )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              CelebrationBurst(trigger: _burstTrigger),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.topic,
    required this.currentIndex,
    required this.total,
    required this.learned,
    required this.onBack,
  });

  final Topic topic;
  final int currentIndex;
  final int total;
  final int learned;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      child: Row(
        children: [
          IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${topic.title} · Vocabulary',
                  style: theme.textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
                Row(
                  children: [
                    Text(
                      '${currentIndex + 1} / $total',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('✅ $learned',
                        style: TextStyle(
                          fontSize: 13,
                          color: topic.color,
                          fontWeight: FontWeight.w700,
                        )),
                  ],
                ),
              ],
            ),
          ),
          FloatingEmoji(emoji: topic.emoji, size: 28, amplitude: 3),
        ],
      ),
    );
  }
}

class _Flashcard extends StatefulWidget {
  const _Flashcard({
    required this.item,
    required this.color,
    required this.isLearned,
    required this.onSpeak,
    required this.onToggle,
    required this.active,
  });

  final VocabItem item;
  final Color color;
  final bool isLearned;
  final VoidCallback onSpeak;
  final VoidCallback onToggle;
  final bool active;

  @override
  State<_Flashcard> createState() => _FlashcardState();
}

class _FlashcardState extends State<_Flashcard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipC;
  bool _showingBack = false;

  @override
  void initState() {
    super.initState();
    _flipC = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void didUpdateWidget(covariant _Flashcard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.id != widget.item.id) {
      _flipC.value = 0;
      _showingBack = false;
    }
  }

  @override
  void dispose() {
    _flipC.dispose();
    super.dispose();
  }

  void _flip() {
    if (_showingBack) {
      _flipC.reverse();
    } else {
      _flipC.forward();
    }
    _showingBack = !_showingBack;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      child: AnimatedScale(
        scale: widget.active ? 1.0 : 0.93,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        child: GestureDetector(
          onTap: _flip,
          child: AnimatedBuilder(
            animation: _flipC,
            builder: (_, _) {
              final angle = _flipC.value * math.pi;
              final showBack = angle > math.pi / 2;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(angle),
                child: showBack
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..rotateY(math.pi),
                        child: _BackSide(
                          item: widget.item,
                          color: widget.color,
                          isLearned: widget.isLearned,
                          onSpeak: widget.onSpeak,
                          onToggle: widget.onToggle,
                        ),
                      )
                    : _FrontSide(
                        item: widget.item,
                        color: widget.color,
                        isLearned: widget.isLearned,
                        onSpeak: widget.onSpeak,
                        onToggle: widget.onToggle,
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({
    required this.color,
    required this.isLearned,
    required this.onSpeak,
    required this.onToggle,
    required this.child,
    required this.footer,
  });

  final Color color;
  final bool isLearned;
  final VoidCallback onSpeak;
  final VoidCallback onToggle;
  final Widget child;
  final String footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color,
            Color.lerp(color, Colors.white, 0.2) ?? color,
          ],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.5),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Stack(
          children: [
            Positioned(
              top: -30,
              right: -30,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -40,
              left: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              top: 14,
              left: 18,
              child: Sparkle(
                size: 18,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
            Positioned(
              top: 40,
              left: 38,
              child: Sparkle(
                size: 10,
                color: Colors.white.withValues(alpha: 0.7),
                phase: 0.4,
              ),
            ),
            Positioned(
              top: 14,
              right: 14,
              child: Row(
                children: [
                  _CircleBtn(
                    icon: Icons.volume_up_rounded,
                    onTap: onSpeak,
                  ),
                  const SizedBox(width: 8),
                  _CircleBtn(
                    icon: isLearned
                        ? Icons.check_circle_rounded
                        : Icons.check_circle_outline,
                    onTap: onToggle,
                    highlighted: isLearned,
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 18,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  footer,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 50),
              child: Center(child: child),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({
    required this.icon,
    required this.onTap,
    this.highlighted = false,
  });
  final IconData icon;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return BounceTap(
      onTap: onTap,
      scale: 0.86,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: highlighted
              ? Colors.white
              : Colors.white.withValues(alpha: 0.25),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: highlighted ? Colors.green.shade600 : Colors.white,
          size: 22,
        ),
      ),
    );
  }
}

class _FrontSide extends StatelessWidget {
  const _FrontSide({
    required this.item,
    required this.color,
    required this.isLearned,
    required this.onSpeak,
    required this.onToggle,
  });

  final VocabItem item;
  final Color color;
  final bool isLearned;
  final VoidCallback onSpeak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      color: color,
      isLearned: isLearned,
      onSpeak: onSpeak,
      onToggle: onToggle,
      footer: '👆 Tap to flip',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FloatingEmoji(emoji: item.emoji, size: 110, amplitude: 8),
          const SizedBox(height: 20),
          Text(
            item.english,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _BackSide extends StatelessWidget {
  const _BackSide({
    required this.item,
    required this.color,
    required this.isLearned,
    required this.onSpeak,
    required this.onToggle,
  });

  final VocabItem item;
  final Color color;
  final bool isLearned;
  final VoidCallback onSpeak;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      color: color,
      isLearned: isLearned,
      onSpeak: onSpeak,
      onToggle: onToggle,
      footer: '👆 Tap to flip back',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              item.english,
              style: TextStyle(
                fontSize: 20,
                color: Colors.white.withValues(alpha: 0.9),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('🇺🇿', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          Text(
            item.uzbek,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          if (item.example != null) ...[
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                '"${item.example}"',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontStyle: FontStyle.italic,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NavBtn extends StatelessWidget {
  const _NavBtn({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return BounceTap(
      onTap: enabled ? onPressed! : () {},
      scale: enabled ? 0.88 : 1.0,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          gradient: enabled
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color,
                    Color.lerp(color, Colors.white, 0.2) ?? color,
                  ],
                )
              : null,
          color: enabled ? null : color.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(18),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}
