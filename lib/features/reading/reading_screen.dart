import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';

import '../../core/storage/progress_repository.dart';
import '../../shared/models/question.dart';
import '../../shared/models/topic.dart';
import '../../shared/widgets/bounce_tap.dart';
import '../../shared/widgets/celebration_overlay.dart';
import '../../shared/widgets/floating_emoji.dart';
import '../../shared/widgets/sparkle.dart';
import '../../shared/widgets/stagger_item.dart';

enum _Phase { intro, questions, result }

class ReadingScreen extends ConsumerStatefulWidget {
  const ReadingScreen({super.key, required this.topic});
  final Topic topic;

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  late final FlutterTts _tts;
  _Phase _phase = _Phase.intro;
  int _questionIndex = 0;
  int _correctCount = 0;
  int? _selectedOption;
  bool _answered = false;
  int _burstTrigger = 0;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _tts = FlutterTts();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.45);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
    _tts.setCancelHandler(() {
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _toggleSpeak(String text) async {
    if (_isSpeaking) {
      await _tts.stop();
      setState(() => _isSpeaking = false);
    } else {
      setState(() => _isSpeaking = true);
      await _tts.speak(text);
    }
  }

  void _startQuestions() {
    _tts.stop();
    setState(() {
      _phase = _Phase.questions;
      _questionIndex = 0;
      _correctCount = 0;
      _selectedOption = null;
      _answered = false;
      _isSpeaking = false;
    });
  }

  void _chooseOption(int index, Question q) {
    if (_answered) return;
    final correct = index == q.correctIndex;
    setState(() {
      _selectedOption = index;
      _answered = true;
      if (correct) {
        _correctCount++;
        _burstTrigger++;
      }
    });
  }

  void _nextQuestion() {
    final total = widget.topic.reading.questions.length;
    if (_questionIndex + 1 >= total) {
      _finishQuiz();
    } else {
      setState(() {
        _questionIndex++;
        _selectedOption = null;
        _answered = false;
      });
    }
  }

  Future<void> _finishQuiz() async {
    final total = widget.topic.reading.questions.length;
    final percent = total == 0 ? 0 : (_correctCount * 100 / total).round();

    final current = ref.read(topicProgressProvider(widget.topic.id));
    if (percent > current.readingScore) {
      await ref
          .read(topicProgressProvider(widget.topic.id).notifier)
          .setSkillScore('reading', percent);
    }

    if (!mounted) return;
    setState(() => _phase = _Phase.result);
  }

  void _restart() {
    setState(() {
      _phase = _Phase.intro;
      _questionIndex = 0;
      _correctCount = 0;
      _selectedOption = null;
      _answered = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final topic = widget.topic;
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
                  _TopBar(topic: topic, onBack: () => context.pop()),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: _buildPhase(topic),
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

  Widget _buildPhase(Topic topic) {
    switch (_phase) {
      case _Phase.intro:
        return _IntroPhase(
          key: const ValueKey('intro'),
          topic: topic,
          isSpeaking: _isSpeaking,
          onToggleSpeak: () => _toggleSpeak(topic.reading.text),
          onStart: _startQuestions,
        );
      case _Phase.questions:
        final q = topic.reading.questions[_questionIndex];
        return _QuestionsPhase(
          key: ValueKey('q$_questionIndex'),
          topic: topic,
          question: q,
          current: _questionIndex + 1,
          total: topic.reading.questions.length,
          selectedOption: _selectedOption,
          answered: _answered,
          onChoose: (i) => _chooseOption(i, q),
          onNext: _nextQuestion,
        );
      case _Phase.result:
        final total = topic.reading.questions.length;
        final percent = total == 0 ? 0 : (_correctCount * 100 / total).round();
        return _ResultPhase(
          key: const ValueKey('result'),
          topic: topic,
          correctCount: _correctCount,
          total: total,
          percent: percent,
          onRetry: _restart,
          onDone: () => context.pop(),
        );
    }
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
          Text('📖', style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reading · O\'qish',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        color: topic.color,
                      ),
                ),
                Text(
                  topic.title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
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

class _IntroPhase extends StatelessWidget {
  const _IntroPhase({
    super.key,
    required this.topic,
    required this.isSpeaking,
    required this.onToggleSpeak,
    required this.onStart,
  });

  final Topic topic;
  final bool isSpeaking;
  final VoidCallback onToggleSpeak;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        children: [
          StaggerItem(
            index: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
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
                    color: topic.color.withValues(alpha: 0.4),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -10,
                    right: -10,
                    child: Sparkle(
                      size: 22,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  Positioned(
                    top: 20,
                    right: 30,
                    child: Sparkle(
                      size: 12,
                      color: Colors.white.withValues(alpha: 0.75),
                      phase: 0.4,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            '📖',
                            style: TextStyle(fontSize: 28),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Read the story',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        topic.reading.text,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          height: 1.6,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 18),
                      BounceTap(
                        onTap: onToggleSpeak,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isSpeaking
                                    ? Icons.stop_rounded
                                    : Icons.volume_up_rounded,
                                color: topic.color,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isSpeaking ? 'To\'xtatish' : 'Tinglash',
                                style: TextStyle(
                                  color: topic.color,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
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
            child: BounceTap(
              onTap: onStart,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('🎯', style: TextStyle(fontSize: 22)),
                    SizedBox(width: 10),
                    Text(
                      'Savollarga o\'tish',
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

class _QuestionsPhase extends StatelessWidget {
  const _QuestionsPhase({
    super.key,
    required this.topic,
    required this.question,
    required this.current,
    required this.total,
    required this.selectedOption,
    required this.answered,
    required this.onChoose,
    required this.onNext,
  });

  final Topic topic;
  final Question question;
  final int current;
  final int total;
  final int? selectedOption;
  final bool answered;
  final ValueChanged<int> onChoose;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'Savol $current / $total',
                style: TextStyle(
                  color: topic.color,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: current / total,
                    minHeight: 10,
                    backgroundColor: topic.color.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation(topic.color),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('❓', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    question.prompt,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(question.options.length, (i) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: StaggerItem(
                index: i,
                delayPerIndex: const Duration(milliseconds: 60),
                child: _OptionTile(
                  option: question.options[i],
                  index: i,
                  selected: selectedOption == i,
                  isCorrect: i == question.correctIndex,
                  showResult: answered,
                  topicColor: topic.color,
                  onTap: () => onChoose(i),
                ),
              ),
            );
          }),
          const Spacer(),
          if (answered)
            _NextButton(
              color: topic.color,
              isLast: current == total,
              onPressed: onNext,
            ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.index,
    required this.selected,
    required this.isCorrect,
    required this.showResult,
    required this.topicColor,
    required this.onTap,
  });

  final String option;
  final int index;
  final bool selected;
  final bool isCorrect;
  final bool showResult;
  final Color topicColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color fg;
    IconData? trailingIcon;

    if (!showResult) {
      bg = Colors.white;
      border = topicColor.withValues(alpha: 0.3);
      fg = Colors.black87;
    } else if (isCorrect) {
      bg = const Color(0xFFE8F5E9);
      border = const Color(0xFF43A047);
      fg = const Color(0xFF1B5E20);
      trailingIcon = Icons.check_circle_rounded;
    } else if (selected && !isCorrect) {
      bg = const Color(0xFFFFEBEE);
      border = const Color(0xFFE53935);
      fg = const Color(0xFFB71C1C);
      trailingIcon = Icons.cancel_rounded;
    } else {
      bg = Colors.white;
      border = Colors.grey.shade300;
      fg = Colors.grey.shade600;
    }

    const letters = ['A', 'B', 'C', 'D', 'E', 'F'];

    return BounceTap(
      onTap: showResult ? () {} : onTap,
      scale: showResult ? 1.0 : 0.97,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 2),
          boxShadow: [
            BoxShadow(
              color: border.withValues(alpha: 0.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: border.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Text(
                letters[index],
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: border,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
            if (trailingIcon != null)
              Icon(trailingIcon, color: border, size: 26),
          ],
        ),
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({
    required this.color,
    required this.isLast,
    required this.onPressed,
  });

  final Color color;
  final bool isLast;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BounceTap(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color,
              Color.lerp(color, Colors.black, 0.08) ?? color,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isLast ? '🏁' : '➡️',
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(width: 10),
            Text(
              isLast ? 'Natijani ko\'rish' : 'Keyingi savol',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultPhase extends StatelessWidget {
  const _ResultPhase({
    super.key,
    required this.topic,
    required this.correctCount,
    required this.total,
    required this.percent,
    required this.onRetry,
    required this.onDone,
  });

  final Topic topic;
  final int correctCount;
  final int total;
  final int percent;
  final VoidCallback onRetry;
  final VoidCallback onDone;

  int get _stars {
    if (percent >= 90) return 3;
    if (percent >= 70) return 2;
    if (percent >= 40) return 1;
    return 0;
  }

  String get _message {
    if (percent == 100) return 'Mukammal! 🎉';
    if (percent >= 70) return 'Ajoyib!';
    if (percent >= 40) return 'Yaxshi, davom eting!';
    return 'Qaytadan urinib ko\'ring';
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
          const SizedBox(height: 14),
          StaggerItem(
            index: 1,
            child: Text(
              _message,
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
                    color: filled ? Colors.amber.shade600 : Colors.grey.shade400,
                    size: 64,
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
                    '$correctCount / $total',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: topic.color,
                    ),
                  ),
                  Text(
                    'to\'g\'ri javob',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.black.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: percent / 100,
                      minHeight: 12,
                      backgroundColor: topic.color.withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation(topic.color),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$percent%',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: topic.color,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          StaggerItem(
            index: 4,
            child: Row(
              children: [
                Expanded(
                  child: BounceTap(
                    onTap: onRetry,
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
                          Icon(Icons.refresh_rounded, color: topic.color),
                          const SizedBox(width: 8),
                          Text(
                            'Qaytarish',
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
                    onTap: onDone,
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
                          Icon(Icons.check_rounded, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'Tugatish',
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
