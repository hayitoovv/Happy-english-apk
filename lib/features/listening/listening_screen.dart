import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../../core/storage/progress_repository.dart';
import '../../shared/models/question.dart';
import '../../shared/models/topic.dart';
import '../../shared/widgets/bounce_tap.dart';
import '../../shared/widgets/celebration_overlay.dart';
import '../../shared/widgets/floating_emoji.dart';
import '../../shared/widgets/sparkle.dart';
import '../../shared/widgets/stagger_item.dart';

enum _Phase { intro, questions, result }

class ListeningScreen extends ConsumerStatefulWidget {
  const ListeningScreen({super.key, required this.topic});
  final Topic topic;

  @override
  ConsumerState<ListeningScreen> createState() => _ListeningScreenState();
}

class _ListeningScreenState extends ConsumerState<ListeningScreen> {
  late final FlutterTts _tts;
  _Phase _phase = _Phase.intro;
  int _questionIndex = 0;
  int _correctCount = 0;
  int? _selectedOption;
  bool _answered = false;
  bool _isSpeaking = false;
  int _playsCount = 0;
  int _burstTrigger = 0;

  @override
  void initState() {
    super.initState();
    _tts = FlutterTts();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.42);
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

  Future<void> _togglePlay() async {
    if (_isSpeaking) {
      await _tts.stop();
      setState(() => _isSpeaking = false);
    } else {
      setState(() {
        _isSpeaking = true;
        _playsCount++;
      });
      await _tts.speak(widget.topic.listening.script);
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
    final total = widget.topic.listening.questions.length;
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
    final total = widget.topic.listening.questions.length;
    final percent = total == 0 ? 0 : (_correctCount * 100 / total).round();

    final current = ref.read(topicProgressProvider(widget.topic.id));
    if (percent > current.listeningScore) {
      await ref
          .read(topicProgressProvider(widget.topic.id).notifier)
          .setSkillScore('listening', percent);
    }

    if (!mounted) return;
    setState(() => _phase = _Phase.result);
  }

  void _restart() {
    _tts.stop();
    setState(() {
      _phase = _Phase.intro;
      _questionIndex = 0;
      _correctCount = 0;
      _selectedOption = null;
      _answered = false;
      _isSpeaking = false;
      _playsCount = 0;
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
              const Color(0xFFAB47BC).withValues(alpha: 0.2),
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
                      duration: const Duration(milliseconds: 320),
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
          playsCount: _playsCount,
          onTogglePlay: _togglePlay,
          onStart: _startQuestions,
        );
      case _Phase.questions:
        final q = topic.listening.questions[_questionIndex];
        return _QuestionsPhase(
          key: ValueKey('q$_questionIndex'),
          topic: topic,
          question: q,
          current: _questionIndex + 1,
          total: topic.listening.questions.length,
          selectedOption: _selectedOption,
          answered: _answered,
          isSpeaking: _isSpeaking,
          onReplay: _togglePlay,
          onChoose: (i) => _chooseOption(i, q),
          onNext: _nextQuestion,
        );
      case _Phase.result:
        final total = topic.listening.questions.length;
        final percent = total == 0 ? 0 : (_correctCount * 100 / total).round();
        return _ResultPhase(
          key: const ValueKey('result'),
          topic: topic,
          correctCount: _correctCount,
          total: total,
          percent: percent,
          script: topic.listening.script,
          isSpeaking: _isSpeaking,
          onReplay: _togglePlay,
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
          const Text('🎧', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Listening · Tinglash',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        color: Colors.purple.shade700,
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

class _IntroPhase extends StatelessWidget {
  const _IntroPhase({
    super.key,
    required this.topic,
    required this.isSpeaking,
    required this.playsCount,
    required this.onTogglePlay,
    required this.onStart,
  });

  final Topic topic;
  final bool isSpeaking;
  final int playsCount;
  final VoidCallback onTogglePlay;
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
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF8E24AA), Color(0xFFAB47BC)],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withValues(alpha: 0.35),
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
                    top: 22,
                    right: 30,
                    child: Sparkle(
                      size: 12,
                      color: Colors.white.withValues(alpha: 0.75),
                      phase: 0.4,
                    ),
                  ),
                  Positioned(
                    bottom: -10,
                    left: -10,
                    child: Sparkle(
                      size: 18,
                      color: Colors.white.withValues(alpha: 0.8),
                      phase: 0.6,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Text('🎧', style: TextStyle(fontSize: 28)),
                          SizedBox(width: 10),
                          Text(
                            'Tinglang',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Audioni tinglang va keyin savollarga javob bering.',
                        style: TextStyle(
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
          const SizedBox(height: 24),
          StaggerItem(
            index: 1,
            child: Center(
              child: _ListeningLottie(
                isSpeaking: isSpeaking,
                onTap: onTogglePlay,
              ),
            ),
          ),
          const SizedBox(height: 14),
          StaggerItem(
            index: 2,
            child: Center(
              child: Text(
                isSpeaking
                    ? 'Audio o\'ynalmoqda...'
                    : playsCount == 0
                        ? 'Tugmani bosing'
                        : 'Qaytadan tinglash uchun bosing',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (playsCount > 0) ...[
            const SizedBox(height: 8),
            StaggerItem(
              index: 3,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '🔁  $playsCount marta eshitdingiz',
                    style: TextStyle(
                      color: Colors.purple.shade700,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 30),
          StaggerItem(
            index: 4,
            child: BounceTap(
              onTap: playsCount == 0 ? () {} : onStart,
              scale: playsCount == 0 ? 1.0 : 0.96,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  gradient: playsCount == 0
                      ? LinearGradient(colors: [
                          Colors.grey.shade300,
                          Colors.grey.shade400
                        ])
                      : const LinearGradient(
                          colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
                        ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: playsCount == 0
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.green.withValues(alpha: 0.3),
                            blurRadius: 12,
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
          if (playsCount == 0) ...[
            const SizedBox(height: 10),
            Text(
              'Avval audioni tinglang',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tappable Lottie animation that represents audio listening state.
/// Plays while TTS is speaking, pauses when not. Tapping toggles TTS.
class _ListeningLottie extends StatefulWidget {
  const _ListeningLottie({required this.isSpeaking, required this.onTap});
  final bool isSpeaking;
  final VoidCallback onTap;

  @override
  State<_ListeningLottie> createState() => _ListeningLottieState();
}

class _ListeningLottieState extends State<_ListeningLottie>
    with TickerProviderStateMixin {
  late final AnimationController _lottieCtrl;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _lottieCtrl = AnimationController(vsync: this);
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    if (widget.isSpeaking) _lottieCtrl.repeat();
  }

  @override
  void didUpdateWidget(covariant _ListeningLottie oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSpeaking && !_lottieCtrl.isAnimating) {
      _lottieCtrl.repeat();
    } else if (!widget.isSpeaking && _lottieCtrl.isAnimating) {
      _lottieCtrl.stop();
    }
  }

  @override
  void dispose() {
    _lottieCtrl.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: SizedBox(
        width: 260,
        height: 260,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Pulsing purple halo behind — only when speaking
            if (widget.isSpeaking)
              AnimatedBuilder(
                animation: _pulse,
                builder: (_, _) {
                  return Container(
                    width: 200 + _pulse.value * 50,
                    height: 200 + _pulse.value * 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.purple.withValues(
                        alpha: 0.18 * (1 - _pulse.value),
                      ),
                    ),
                  );
                },
              ),
            Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [Color(0xFFF5E6FA), Color(0xFFEADDF3)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withValues(alpha: 0.22),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipOval(
                child: Lottie.asset(
                  'assets/lottie/listening_audio.json',
                  controller: _lottieCtrl,
                  fit: BoxFit.contain,
                  onLoaded: (composition) {
                    _lottieCtrl.duration = composition.duration;
                    if (widget.isSpeaking) _lottieCtrl.repeat();
                  },
                ),
              ),
            ),
            // Overlay play/stop icon badge at bottom-right
            Positioned(
              right: 10,
              bottom: 10,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: widget.isSpeaking
                        ? const [Color(0xFFE53935), Color(0xFFEF5350)]
                        : const [Color(0xFF8E24AA), Color(0xFFAB47BC)],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: (widget.isSpeaking
                              ? Colors.red
                              : Colors.purple)
                          .withValues(alpha: 0.5),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  widget.isSpeaking
                      ? Icons.stop_rounded
                      : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
          ],
        ),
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
    required this.isSpeaking,
    required this.onReplay,
    required this.onChoose,
    required this.onNext,
  });

  final Topic topic;
  final Question question;
  final int current;
  final int total;
  final int? selectedOption;
  final bool answered;
  final bool isSpeaking;
  final VoidCallback onReplay;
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
                  color: Colors.purple.shade700,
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
                    backgroundColor: Colors.purple.withValues(alpha: 0.2),
                    valueColor:
                        AlwaysStoppedAnimation(Colors.purple.shade600),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          BounceTap(
            onTap: onReplay,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.purple.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    isSpeaking
                        ? Icons.stop_rounded
                        : Icons.replay_rounded,
                    color: Colors.purple.shade700,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isSpeaking
                        ? 'To\'xtatish'
                        : 'Audioni qayta tinglash',
                    style: TextStyle(
                      color: Colors.purple.shade700,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  const Text('🎧', style: TextStyle(fontSize: 20)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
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
          const SizedBox(height: 16),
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
                  accentColor: Colors.purple.shade600,
                  onTap: () => onChoose(i),
                ),
              ),
            );
          }),
          const Spacer(),
          if (answered)
            _NextButton(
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
    required this.accentColor,
    required this.onTap,
  });

  final String option;
  final int index;
  final bool selected;
  final bool isCorrect;
  final bool showResult;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color fg;
    IconData? trailingIcon;

    if (!showResult) {
      bg = Colors.white;
      border = accentColor.withValues(alpha: 0.3);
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
    required this.isLast,
    required this.onPressed,
  });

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
          gradient: const LinearGradient(
            colors: [Color(0xFF8E24AA), Color(0xFFAB47BC)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.purple.withValues(alpha: 0.4),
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

class _ResultPhase extends StatefulWidget {
  const _ResultPhase({
    super.key,
    required this.topic,
    required this.correctCount,
    required this.total,
    required this.percent,
    required this.script,
    required this.isSpeaking,
    required this.onReplay,
    required this.onRetry,
    required this.onDone,
  });

  final Topic topic;
  final int correctCount;
  final int total;
  final int percent;
  final String script;
  final bool isSpeaking;
  final VoidCallback onReplay;
  final VoidCallback onRetry;
  final VoidCallback onDone;

  @override
  State<_ResultPhase> createState() => _ResultPhaseState();
}

class _ResultPhaseState extends State<_ResultPhase> {
  bool _showScript = false;

  int get _stars {
    if (widget.percent >= 90) return 3;
    if (widget.percent >= 70) return 2;
    if (widget.percent >= 40) return 1;
    return 0;
  }

  String get _message {
    if (widget.percent == 100) return 'Mukammal tinglovchi! 🎉';
    if (widget.percent >= 70) return 'Ajoyib quloqlar!';
    if (widget.percent >= 40) return 'Yaxshi, davom eting';
    return 'Yana tinglab ko\'ring';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Column(
        children: [
          StaggerItem(
            index: 0,
            child: Text(
              _stars == 3 ? '🏆' : (_stars >= 1 ? '⭐' : '💪'),
              style: const TextStyle(fontSize: 72),
            ),
          ),
          const SizedBox(height: 10),
          StaggerItem(
            index: 1,
            child: Text(
              _message,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.purple.shade700,
                    fontWeight: FontWeight.w800,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 18),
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
                    size: 58,
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 18),
          StaggerItem(
            index: 3,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withValues(alpha: 0.15),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    '${widget.correctCount} / ${widget.total}',
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: Colors.purple.shade700,
                    ),
                  ),
                  Text(
                    'to\'g\'ri javob',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: widget.percent / 100,
                      minHeight: 12,
                      backgroundColor:
                          Colors.purple.withValues(alpha: 0.2),
                      valueColor:
                          AlwaysStoppedAnimation(Colors.purple.shade600),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.percent}%',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.purple.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          StaggerItem(
            index: 4,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () =>
                        setState(() => _showScript = !_showScript),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Text('📜', style: TextStyle(fontSize: 22)),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Audio matni (script)',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          BounceTap(
                            onTap: widget.onReplay,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.purple.shade100,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                widget.isSpeaking
                                    ? Icons.stop_rounded
                                    : Icons.volume_up_rounded,
                                color: Colors.purple.shade700,
                                size: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _showScript
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_showScript)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.purple.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.purple.shade100),
                        ),
                        child: Text(
                          widget.script,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.5,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          StaggerItem(
            index: 5,
            child: Row(
              children: [
                Expanded(
                  child: BounceTap(
                    onTap: widget.onRetry,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.purple.shade400,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.refresh_rounded,
                              color: Colors.purple.shade700),
                          const SizedBox(width: 8),
                          Text(
                            'Qaytarish',
                            style: TextStyle(
                              color: Colors.purple.shade700,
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
                    onTap: widget.onDone,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8E24AA), Color(0xFFAB47BC)],
                        ),
                        borderRadius: BorderRadius.circular(18),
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
