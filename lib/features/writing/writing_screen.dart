import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/gemini_writing_service.dart';
import '../../core/storage/progress_repository.dart';
import '../../shared/models/topic.dart';
import '../../shared/widgets/bounce_tap.dart';
import '../../shared/widgets/celebration_overlay.dart';
import '../../shared/widgets/floating_emoji.dart';
import '../../shared/widgets/sparkle.dart';
import '../../shared/widgets/stagger_item.dart';

enum _Phase { intro, write, processing, result, error }

class WritingScreen extends ConsumerStatefulWidget {
  const WritingScreen({super.key, required this.topic});
  final Topic topic;

  @override
  ConsumerState<WritingScreen> createState() => _WritingScreenState();
}

class _WritingScreenState extends ConsumerState<WritingScreen> {
  final _textController = TextEditingController();
  final _focus = FocusNode();
  final GeminiWritingService _gemini = GeminiWritingService();
  _Phase _phase = _Phase.intro;
  int _burstTrigger = 0;
  GeminiWritingResult? _result;
  String _errorMessage = '';

  @override
  void dispose() {
    _textController.dispose();
    _focus.dispose();
    _gemini.dispose();
    super.dispose();
  }

  int _countSentences(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed
        .split(RegExp(r'[.!?]'))
        .where((s) => s.trim().split(RegExp(r'\s+')).length >= 2)
        .length;
  }

  int _countWords(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).length;
  }

  void _insertWord(String word) {
    final text = _textController.text;
    final sel = _textController.selection;
    String before = text;
    String after = '';
    int cursor = text.length;
    if (sel.isValid && sel.start >= 0 && sel.start <= text.length) {
      before = text.substring(0, sel.start);
      after = text.substring(sel.end);
      cursor = sel.start;
    }
    final needsSpaceBefore = before.isNotEmpty && !before.endsWith(' ');
    final prefix = needsSpaceBefore ? ' ' : '';
    final insert = '$prefix$word ';
    final newText = '$before$insert$after';
    _textController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: cursor + insert.length),
    );
    _focus.requestFocus();
  }

  void _startWriting() {
    setState(() => _phase = _Phase.write);
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _focus.requestFocus();
    });
  }

  Future<void> _evaluate() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _focus.unfocus();
    setState(() => _phase = _Phase.processing);

    try {
      final task = widget.topic.writing;
      final result = await _gemini.evaluate(
        userText: text,
        taskPrompt: task.prompt,
        sampleAnswer: task.sampleAnswer,
        suggestedKeywords: task.suggestedKeywords,
        minSentences: task.minSentences,
      );

      final current = ref.read(topicProgressProvider(widget.topic.id));
      if (result.score > current.writingScore) {
        await ref
            .read(topicProgressProvider(widget.topic.id).notifier)
            .setSkillScore('writing', result.score);
      }

      if (!mounted) return;
      setState(() {
        _result = result;
        _phase = _Phase.result;
      });
      if (result.score >= 70) setState(() => _burstTrigger++);
    } catch (e) {
      if (!mounted) return;
      final msg = e is GeminiException
          ? e.message
          : 'Tahlil qilib bo\'lmadi. Internetni tekshiring.';
      setState(() {
        _errorMessage = msg;
        _phase = _Phase.error;
      });
    }
  }

  void _restart() {
    setState(() {
      _phase = _Phase.intro;
      _result = null;
      _errorMessage = '';
      _textController.clear();
    });
  }

  void _useSample() {
    _textController.text = widget.topic.writing.sampleAnswer;
    setState(() {
      _phase = _Phase.write;
      _result = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final topic = widget.topic;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              topic.color.withValues(alpha: 0.15),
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
          onStart: _startWriting,
        );
      case _Phase.write:
        return _WritePhase(
          key: const ValueKey('write'),
          topic: topic,
          controller: _textController,
          focusNode: _focus,
          countWords: _countWords,
          countSentences: _countSentences,
          onInsertWord: _insertWord,
          onEvaluate: _evaluate,
        );
      case _Phase.processing:
        return const _ProcessingPhase(key: ValueKey('processing'));
      case _Phase.error:
        return _ErrorPhase(
          key: const ValueKey('error'),
          topic: topic,
          message: _errorMessage,
          onBack: () => setState(() => _phase = _Phase.write),
        );
      case _Phase.result:
        return _ResultPhase(
          key: const ValueKey('result'),
          topic: topic,
          result: _result!,
          userText: _textController.text,
          sample: topic.writing.sampleAnswer,
          onRetry: _restart,
          onDone: () => context.pop(),
          onUseSample: _useSample,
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
          const Text('✏️', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Writing · Yozish',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        color: Colors.orange.shade800,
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
  const _IntroPhase({super.key, required this.topic, required this.onStart});
  final Topic topic;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final task = topic.writing;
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
                  colors: [Color(0xFFFFB300), Color(0xFFFFCA28)],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withValues(alpha: 0.3),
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
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  Positioned(
                    top: 24,
                    right: 26,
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
                          Text('📝', style: TextStyle(fontSize: 28)),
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
                      const SizedBox(height: 6),
                      Text(
                        task.uzbekPrompt,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.95),
                          fontSize: 15,
                          height: 1.3,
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
                    offset: const Offset(0, 4),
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
                        'Maslahatlar',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _tip('Kamida ${task.minSentences} ta gap yozing'),
                  _tip('Gaplar bosh harf bilan boshlanadi'),
                  _tip('Gap oxirida nuqta (.) qo\'ying'),
                  _tip('AI yozganingizni baholab maslahat beradi'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          StaggerItem(
            index: 2,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text('🔑', style: TextStyle(fontSize: 22)),
                      SizedBox(width: 8),
                      Text(
                        'Kalit so\'zlar',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: task.suggestedKeywords
                        .map(
                          (kw) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              kw,
                              style: TextStyle(
                                color: Colors.orange.shade900,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          StaggerItem(
            index: 3,
            child: BounceTap(
              onTap: onStart,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF9800), Color(0xFFFFB300)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.withValues(alpha: 0.4),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('✍️', style: TextStyle(fontSize: 22)),
                    SizedBox(width: 10),
                    Text(
                      'Yozishni boshlash',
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

  Widget _tip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('✓  ',
              style: TextStyle(
                  color: Colors.green, fontWeight: FontWeight.w800)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

class _WritePhase extends StatefulWidget {
  const _WritePhase({
    super.key,
    required this.topic,
    required this.controller,
    required this.focusNode,
    required this.countWords,
    required this.countSentences,
    required this.onInsertWord,
    required this.onEvaluate,
  });

  final Topic topic;
  final TextEditingController controller;
  final FocusNode focusNode;
  final int Function(String) countWords;
  final int Function(String) countSentences;
  final ValueChanged<String> onInsertWord;
  final VoidCallback onEvaluate;

  @override
  State<_WritePhase> createState() => _WritePhaseState();
}

class _WritePhaseState extends State<_WritePhase> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    final sentences = widget.countSentences(text);
    final words = widget.countWords(text);
    final task = widget.topic.writing;
    final sentencesOk = sentences >= task.minSentences;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PromptBanner(task: task),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      _Counter(
                        icon: '📝',
                        label: 'Gaplar',
                        value: '$sentences / ${task.minSentences}',
                        color: sentencesOk ? Colors.green : Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      _Counter(
                        icon: '🔤',
                        label: 'So\'zlar',
                        value: '$words',
                        color: Colors.blue,
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: text.isEmpty
                            ? null
                            : () {
                                widget.controller.clear();
                              },
                        tooltip: 'Tozalash',
                        icon: const Icon(Icons.clear_all_rounded),
                      ),
                    ],
                  ),
                  const Divider(height: 12),
                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      focusNode: widget.focusNode,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(fontSize: 17, height: 1.5),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText:
                            'Bu yerga yozing...\n\nMisol: My family is big.',
                        hintStyle: TextStyle(
                          color: Colors.grey.shade400,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          _WordBank(
            keywords: task.suggestedKeywords,
            onTap: widget.onInsertWord,
          ),
          const SizedBox(height: 10),
          BounceTap(
            onTap: text.trim().isEmpty ? () {} : widget.onEvaluate,
            scale: text.trim().isEmpty ? 1.0 : 0.96,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: text.trim().isEmpty
                    ? LinearGradient(colors: [
                        Colors.grey.shade300,
                        Colors.grey.shade400
                      ])
                    : const LinearGradient(
                        colors: [Color(0xFF43A047), Color(0xFF66BB6A)],
                      ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('🤖', style: TextStyle(fontSize: 20)),
                  SizedBox(width: 8),
                  Text(
                    'AI tahlil qilsin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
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

class _PromptBanner extends StatelessWidget {
  const _PromptBanner({required this.task});
  final dynamic task;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          const Text('📝', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.prompt,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  task.uzbekPrompt,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black.withValues(alpha: 0.6),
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

class _Counter extends StatelessWidget {
  const _Counter({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  final String icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            '$label: ',
            style: TextStyle(
              color: color.withValues(alpha: 0.75),
              fontSize: 12,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _WordBank extends StatelessWidget {
  const _WordBank({required this.keywords, required this.onTap});
  final List<String> keywords;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: keywords.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final kw = keywords[i];
          return BounceTap(
            onTap: () {
              HapticFeedback.lightImpact();
              onTap(kw);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFB74D), Color(0xFFFFA726)],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    kw,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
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
              'Gemini yozganingizni baholayapti 🤖',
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
    required this.onBack,
  });
  final Topic topic;
  final String message;
  final VoidCallback onBack;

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
            onTap: onBack,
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
        ],
      ),
    );
  }
}

class _ResultPhase extends StatefulWidget {
  const _ResultPhase({
    super.key,
    required this.topic,
    required this.result,
    required this.userText,
    required this.sample,
    required this.onRetry,
    required this.onDone,
    required this.onUseSample,
  });

  final Topic topic;
  final GeminiWritingResult result;
  final String userText;
  final String sample;
  final VoidCallback onRetry;
  final VoidCallback onDone;
  final VoidCallback onUseSample;

  @override
  State<_ResultPhase> createState() => _ResultPhaseState();
}

class _ResultPhaseState extends State<_ResultPhase> {
  bool _showSample = false;

  int get _stars {
    final s = widget.result.score;
    if (s >= 90) return 3;
    if (s >= 70) return 2;
    if (s >= 40) return 1;
    return 0;
  }

  String get _message {
    final s = widget.result.score;
    if (s >= 90) return 'Mukammal yozibsiz! 🎉';
    if (s >= 70) return 'Ajoyib!';
    if (s >= 40) return 'Yaxshi, biroz yaxshilang';
    return 'Yana urinib ko\'ring';
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;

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
                    widget.topic.color,
                    Color.lerp(widget.topic.color, Colors.white, 0.2) ??
                        widget.topic.color,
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
                    '${r.score} / 100',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (r.feedbackUz.trim().isNotEmpty)
            StaggerItem(
              index: 1,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('💬', style: TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        r.feedbackUz,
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
            child: Row(
              children: [
                Expanded(
                  child: _MiniScore(
                    emoji: '📝',
                    label: 'Grammatika',
                    value: r.grammarScore,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniScore(
                    emoji: '💡',
                    label: 'Mazmun',
                    value: r.contentScore,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MiniScore(
                    emoji: '📏',
                    label: 'Gaplar',
                    value: r.sentenceCount,
                    isPercent: false,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (r.strengths.trim().isNotEmpty)
            StaggerItem(
              index: 3,
              child: _InfoCard(
                emoji: '✅',
                title: 'Yaxshi tomonlari',
                text: r.strengths,
                color: Colors.green,
              ),
            ),
          if (r.improvements.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            StaggerItem(
              index: 4,
              child: _InfoCard(
                emoji: '💪',
                title: 'Yaxshilash mumkin',
                text: r.improvements,
                color: Colors.orange,
              ),
            ),
          ],
          const SizedBox(height: 14),
          StaggerItem(
            index: 5,
            child: _SideBySide(
              userText: widget.userText,
              correctedText: r.correctedText,
            ),
          ),
          const SizedBox(height: 14),
          StaggerItem(
            index: 6,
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
                    onTap: () => setState(() => _showSample = !_showSample),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Text('💡', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Namunaviy javob',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Icon(
                            _showSample
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_showSample)
                    Padding(
                      padding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.amber.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.sample,
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.5,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            const SizedBox(height: 10),
                            BounceTap(
                              onTap: widget.onUseSample,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade600,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.content_copy_rounded,
                                        color: Colors.white, size: 16),
                                    SizedBox(width: 6),
                                    Text(
                                      'Qayta yozish uchun ishlatish',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          StaggerItem(
            index: 7,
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
                          color: widget.topic.color.withValues(alpha: 0.5),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.refresh_rounded,
                              color: widget.topic.color),
                          const SizedBox(width: 8),
                          Text(
                            'Qaytarish',
                            style: TextStyle(
                              color: widget.topic.color,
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
                        gradient: LinearGradient(
                          colors: [
                            widget.topic.color,
                            Color.lerp(
                                    widget.topic.color, Colors.black, 0.08) ??
                                widget.topic.color,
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

class _MiniScore extends StatelessWidget {
  const _MiniScore({
    required this.emoji,
    required this.label,
    required this.value,
    this.isPercent = true,
  });
  final String emoji;
  final String label;
  final int value;
  final bool isPercent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          Text(
            isPercent ? '$value%' : '$value',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: Colors.black.withValues(alpha: 0.55),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.emoji,
    required this.title,
    required this.text,
    required this.color,
  });
  final String emoji;
  final String title;
  final String text;
  final MaterialColor color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: color.shade900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: const TextStyle(fontSize: 14, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SideBySide extends StatelessWidget {
  const _SideBySide({
    required this.userText,
    required this.correctedText,
  });

  final String userText;
  final String correctedText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('🔄', style: TextStyle(fontSize: 20)),
              SizedBox(width: 8),
              Text(
                'Taqqoslash',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _block(
            label: 'Siz yozgan',
            labelColor: Colors.grey.shade700,
            bgColor: Colors.grey.shade100,
            borderColor: Colors.grey.shade300,
            text: userText.isEmpty ? '—' : userText,
          ),
          const SizedBox(height: 10),
          _block(
            label: 'AI tavsiya qiladi',
            labelColor: Colors.green.shade800,
            bgColor: Colors.green.shade50,
            borderColor: Colors.green.shade300,
            text: correctedText.isEmpty ? '—' : correctedText,
          ),
        ],
      ),
    );
  }

  Widget _block({
    required String label,
    required Color labelColor,
    required Color bgColor,
    required Color borderColor,
    required String text,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );
  }
}
