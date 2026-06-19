import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/audio_recorder_service.dart';
import '../../core/services/gemini_speaking_service.dart';
import '../../core/storage/progress_repository.dart';
import '../../shared/models/topic.dart';
import '../../shared/widgets/bounce_tap.dart';
import '../../shared/widgets/celebration_overlay.dart';
import '../../shared/widgets/floating_emoji.dart';
import '../../shared/widgets/sparkle.dart';
import '../../shared/widgets/stagger_item.dart';

enum _Phase { intro, record, processing, result, error }

class SpeakingScreen extends ConsumerStatefulWidget {
  const SpeakingScreen({super.key, required this.topic});
  final Topic topic;

  @override
  ConsumerState<SpeakingScreen> createState() => _SpeakingScreenState();
}

class _SpeakingScreenState extends ConsumerState<SpeakingScreen> {
  late final FlutterTts _tts;
  final AudioRecorderService _recorder = AudioRecorderService();
  final GeminiSpeakingService _gemini = GeminiSpeakingService();

  _Phase _phase = _Phase.intro;
  bool _isSpeaking = false;
  bool _isRecording = false;
  DateTime? _recordStartedAt;
  Timer? _tickTimer;
  int _elapsedSeconds = 0;
  double _amplitudeDb = -45;
  StreamSubscription? _ampSub;

  GeminiSpeakingResult? _result;
  String _errorMessage = '';
  int _burstTrigger = 0;
  File? _lastRecordedFile;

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
    _tickTimer?.cancel();
    _ampSub?.cancel();
    _recorder.dispose();
    _gemini.dispose();
    _tts.stop();
    _cleanupFile();
    super.dispose();
  }

  Future<void> _cleanupFile() async {
    try {
      final f = _lastRecordedFile;
      if (f != null && await f.exists()) {
        await f.delete();
      }
    } catch (_) {}
  }

  Future<void> _toggleTts(String text) async {
    if (_isRecording) return;
    if (_isSpeaking) {
      await _tts.stop();
      setState(() => _isSpeaking = false);
    } else {
      setState(() => _isSpeaking = true);
      await _tts.speak(text);
    }
  }

  Future<void> _startRecording() async {
    await _tts.stop();
    final hasPerm = await _recorder.hasPermission();
    if (!hasPerm) {
      setState(() {
        _phase = _Phase.error;
        _errorMessage =
            'Mikrofon ruxsati berilmagan. Telefon sozlamalaridan ruxsat bering.';
      });
      return;
    }

    await _cleanupFile();

    try {
      await _recorder.start();
    } catch (e) {
      setState(() {
        _phase = _Phase.error;
        _errorMessage = 'Yozib olishni boshlab bo\'lmadi: $e';
      });
      return;
    }

    HapticFeedback.lightImpact();
    _recordStartedAt = DateTime.now();
    _elapsedSeconds = 0;
    _amplitudeDb = -45;

    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsedSeconds = _recordStartedAt == null
            ? 0
            : DateTime.now().difference(_recordStartedAt!).inSeconds;
      });
    });

    await _ampSub?.cancel();
    _ampSub = _recorder.amplitudeStream().listen((amp) {
      if (!mounted) return;
      setState(() => _amplitudeDb = amp.current);
    });

    setState(() {
      _phase = _Phase.record;
      _isRecording = true;
    });
  }

  Future<void> _stopAndEvaluate() async {
    if (!_isRecording) return;
    _tickTimer?.cancel();
    await _ampSub?.cancel();
    _ampSub = null;

    File? file;
    try {
      file = await _recorder.stop();
    } catch (e) {
      setState(() {
        _phase = _Phase.error;
        _errorMessage = 'Yozib olishni to\'xtatib bo\'lmadi: $e';
        _isRecording = false;
      });
      return;
    }

    if (!mounted) return;
    setState(() => _isRecording = false);

    if (file == null) {
      setState(() {
        _phase = _Phase.error;
        _errorMessage = 'Audio fayl topilmadi';
      });
      return;
    }
    _lastRecordedFile = file;

    setState(() => _phase = _Phase.processing);

    try {
      final task = widget.topic.speaking;
      final result = await _gemini.evaluate(
        audioFile: file,
        taskPrompt: task.prompt,
        modelAnswer: task.modelAnswer,
      );

      final current = ref.read(topicProgressProvider(widget.topic.id));
      if (result.score > current.speakingScore) {
        await ref
            .read(topicProgressProvider(widget.topic.id).notifier)
            .setSkillScore('speaking', result.score);
      }

      if (!mounted) return;
      setState(() {
        _result = result;
        _phase = _Phase.result;
      });
      if (result.score >= 70) setState(() => _burstTrigger++);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _Phase.error;
        _errorMessage =
            'Tahlil qilib bo\'lmadi. Internet aloqasini tekshiring.\n\n$e';
      });
    }
  }

  Future<void> _cancelRecording() async {
    _tickTimer?.cancel();
    await _ampSub?.cancel();
    _ampSub = null;
    try {
      await _recorder.cancel();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _phase = _Phase.intro;
      _isRecording = false;
    });
  }

  void _reset() {
    _cleanupFile();
    setState(() {
      _phase = _Phase.intro;
      _result = null;
      _errorMessage = '';
      _elapsedSeconds = 0;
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
              const Color(0xFF42A5F5).withValues(alpha: 0.2),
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
          onToggleTts: () => _toggleTts(topic.speaking.modelAnswer),
          onStart: _startRecording,
        );
      case _Phase.record:
        return _RecordPhase(
          key: const ValueKey('record'),
          topic: topic,
          elapsedSeconds: _elapsedSeconds,
          amplitudeDb: _amplitudeDb,
          onStop: _stopAndEvaluate,
          onCancel: _cancelRecording,
        );
      case _Phase.processing:
        return const _ProcessingPhase(key: ValueKey('processing'));
      case _Phase.result:
        return _ResultPhase(
          key: const ValueKey('result'),
          topic: topic,
          result: _result!,
          isSpeakingModel: _isSpeaking,
          onSpeakModel: () => _toggleTts(topic.speaking.modelAnswer),
          onRetry: _reset,
          onDone: () => context.pop(),
        );
      case _Phase.error:
        return _ErrorPhase(
          key: const ValueKey('error'),
          topic: topic,
          message: _errorMessage,
          onRetry: _reset,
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
          const Text('🎤', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Speaking · Gapirish',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        color: Colors.blue.shade700,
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
    required this.onToggleTts,
    required this.onStart,
  });

  final Topic topic;
  final bool isSpeaking;
  final VoidCallback onToggleTts;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final task = topic.speaking;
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
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1E88E5), Color(0xFF42A5F5)],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.35),
                    blurRadius: 18,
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
                    right: 28,
                    child: Sparkle(
                      size: 12,
                      color: Colors.white.withValues(alpha: 0.75),
                      phase: 0.4,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Text('🎤', style: TextStyle(fontSize: 28)),
                          SizedBox(width: 10),
                          Text(
                            'Vazifa',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        task.prompt,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        task.uzbekPrompt,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 14,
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
                      Text('👂', style: TextStyle(fontSize: 22)),
                      SizedBox(width: 8),
                      Text(
                        'Namunani eshiting',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    task.modelAnswer,
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 14),
                  BounceTap(
                    onTap: onToggleTts,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSpeaking
                                ? Icons.stop_rounded
                                : Icons.volume_up_rounded,
                            color: Colors.blue.shade700,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isSpeaking ? 'To\'xtatish' : 'Tinglash',
                            style: TextStyle(
                              color: Colors.blue.shade700,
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
            ),
          ),
          const SizedBox(height: 18),
          StaggerItem(
            index: 2,
            child: BounceTap(
              onTap: onStart,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1976D2), Color(0xFF42A5F5)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withValues(alpha: 0.4),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('🎤', style: TextStyle(fontSize: 22)),
                    SizedBox(width: 10),
                    Text(
                      'Gapirishni boshlash',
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

class _RecordPhase extends StatelessWidget {
  const _RecordPhase({
    super.key,
    required this.topic,
    required this.elapsedSeconds,
    required this.amplitudeDb,
    required this.onStop,
    required this.onCancel,
  });

  final Topic topic;
  final int elapsedSeconds;
  final double amplitudeDb;
  final VoidCallback onStop;
  final VoidCallback onCancel;

  String _fmtTime(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final sec = (s % 60).toString().padLeft(2, '0');
    return '$m:$sec';
  }

  @override
  Widget build(BuildContext context) {
    // Amplitude is in dBFS, typically ranges -60..0. Map to 0..1.
    final normalized = ((amplitudeDb + 50) / 50).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.blue.shade100),
            ),
            child: Row(
              children: [
                const Text('🎯', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    topic.speaking.prompt,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Text(
            _fmtTime(elapsedSeconds),
            style: TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.w900,
              color: Colors.blue.shade700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Yozib olinmoqda',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          _BigMic(
            amplitudeNormalized: normalized,
            onStop: onStop,
          ),
          const SizedBox(height: 14),
          Text(
            'To\'xtatish uchun tugmani bosing',
            style: TextStyle(
              color: Colors.black.withValues(alpha: 0.55),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          BounceTap(
            onTap: onCancel,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 22, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.close_rounded, color: Colors.grey.shade700),
                  const SizedBox(width: 8),
                  Text(
                    'Bekor qilish',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BigMic extends StatefulWidget {
  const _BigMic({
    required this.amplitudeNormalized,
    required this.onStop,
  });

  final double amplitudeNormalized;
  final VoidCallback onStop;

  @override
  State<_BigMic> createState() => _BigMicState();
}

class _BigMicState extends State<_BigMic>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amp = widget.amplitudeNormalized;
    return GestureDetector(
      onTap: widget.onStop,
      child: SizedBox(
        width: 200,
        height: 200,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _pulse,
              builder: (_, _) {
                return Container(
                  width: 200 * (0.6 + _pulse.value * 0.4),
                  height: 200 * (0.6 + _pulse.value * 0.4),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(
                      alpha: 0.25 * (1 - _pulse.value),
                    ),
                    shape: BoxShape.circle,
                  ),
                );
              },
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 130 + amp * 30,
              height: 130 + amp * 30,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.18 + amp * 0.15),
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFE53935), Color(0xFFEF5350)],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withValues(alpha: 0.6),
                    blurRadius: 26,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.stop_rounded,
                color: Colors.white,
                size: 62,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProcessingPhase extends StatelessWidget {
  const _ProcessingPhase({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(strokeWidth: 5),
            ),
            const SizedBox(height: 24),
            Text(
              'AI tahlil qilmoqda...',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Gemini talaffuzingizni baholayapti 🤖',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorPhase extends StatelessWidget {
  const _ErrorPhase({
    super.key,
    required this.topic,
    required this.message,
    required this.onRetry,
  });
  final Topic topic;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 24),
          const Text('😞', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 16),
          Text(
            'Xatolik',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
          ),
          const SizedBox(height: 24),
          BounceTap(
            onTap: onRetry,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [topic.color, topic.color.withValues(alpha: 0.8)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh_rounded, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    'Qaytadan urinish',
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
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ResultPhase extends StatelessWidget {
  const _ResultPhase({
    super.key,
    required this.topic,
    required this.result,
    required this.isSpeakingModel,
    required this.onSpeakModel,
    required this.onRetry,
    required this.onDone,
  });

  final Topic topic;
  final GeminiSpeakingResult result;
  final bool isSpeakingModel;
  final VoidCallback onSpeakModel;
  final VoidCallback onRetry;
  final VoidCallback onDone;

  int get _stars {
    if (result.score >= 90) return 3;
    if (result.score >= 70) return 2;
    if (result.score >= 40) return 1;
    return 0;
  }

  String get _message {
    if (result.score >= 90) return 'Mukammal talaffuz! 🎉';
    if (result.score >= 70) return 'Ajoyib!';
    if (result.score >= 40) return 'Yaxshi, mashq qilib ko\'ring';
    return 'Yana urinib ko\'ring';
  }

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
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    topic.color,
                    Color.lerp(topic.color, Colors.white, 0.2) ?? topic.color,
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Text(
                    _stars == 3 ? '🏆' : (_stars >= 1 ? '⭐' : '💪'),
                    style: const TextStyle(fontSize: 60),
                  ),
                  Text(
                    _message,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (i) {
                      final filled = i < _stars;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          filled
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: filled
                              ? Colors.amber.shade300
                              : Colors.white.withValues(alpha: 0.4),
                          size: 44,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${result.score} / 100',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (result.accuracyPercent > 0)
                    Text(
                      'Mos kelish: ${result.accuracyPercent}%',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (result.feedbackUz.trim().isNotEmpty)
            StaggerItem(
              index: 1,
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('💬', style: TextStyle(fontSize: 24)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        result.feedbackUz,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          StaggerItem(
            index: 2,
            child: _Card(
              emoji: '🗣️',
              title: 'Siz aytdingiz',
              body: result.transcription.trim().isEmpty
                  ? Text(
                      '(Hech narsa eshitilmadi)',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontStyle: FontStyle.italic,
                      ),
                    )
                  : Text(
                      result.transcription,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.4,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 14),
          StaggerItem(
            index: 3,
            child: _Card(
              emoji: '💡',
              title: 'Namuna',
              trailing: BounceTap(
                onTap: onSpeakModel,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isSpeakingModel
                        ? Icons.stop_rounded
                        : Icons.volume_up_rounded,
                    color: Colors.blue.shade700,
                    size: 18,
                  ),
                ),
              ),
              body: Text(
                topic.speaking.modelAnswer,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
          if (result.pronunciationNotes.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            StaggerItem(
              index: 4,
              child: _Card(
                emoji: '🔤',
                title: 'Talaffuz',
                body: Text(
                  result.pronunciationNotes,
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
              ),
            ),
          ],
          const SizedBox(height: 22),
          StaggerItem(
            index: 5,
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

class _Card extends StatelessWidget {
  const _Card({
    required this.emoji,
    required this.title,
    required this.body,
    this.trailing,
  });

  final String emoji;
  final String title;
  final Widget body;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 8),
          body,
        ],
      ),
    );
  }
}
