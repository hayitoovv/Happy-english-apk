import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/progress_repository.dart';
import '../../shared/models/topic.dart';
import '../../shared/models/vocab_item.dart';
import '../../shared/widgets/bounce_tap.dart';
import 'game_shell.dart';

enum _Phase { intro, play, result }

const int _pairsPerRound = 5;

class MatchingGame extends ConsumerStatefulWidget {
  const MatchingGame({super.key, required this.topic, required this.onBack});
  final Topic topic;
  final VoidCallback onBack;

  @override
  ConsumerState<MatchingGame> createState() => _MatchingGameState();
}

class _MatchingGameState extends ConsumerState<MatchingGame> {
  _Phase _phase = _Phase.intro;
  List<VocabItem> _pairs = [];
  List<VocabItem> _shuffledPictures = [];
  int _burstTrigger = 0;
  int _shakeTrigger = 0;
  String? _selectedWordId;
  String? _wrongMatchId;
  final Set<String> _matchedIds = {};
  int _attempts = 0;
  DateTime? _startedAt;
  Timer? _timer;
  int _elapsedSeconds = 0;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _newRound() {
    final rng = Random();
    final vocab = List<VocabItem>.from(widget.topic.vocabulary);
    vocab.shuffle(rng);
    _pairs = vocab.take(_pairsPerRound).toList();
    _shuffledPictures = List<VocabItem>.from(_pairs)..shuffle(rng);
    _selectedWordId = null;
    _wrongMatchId = null;
    _matchedIds.clear();
    _attempts = 0;
    _elapsedSeconds = 0;
  }

  void _startGame() {
    _newRound();
    _startedAt = DateTime.now();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsedSeconds = _startedAt == null
            ? 0
            : DateTime.now().difference(_startedAt!).inSeconds;
      });
    });
    setState(() => _phase = _Phase.play);
  }

  void _tapWord(VocabItem item) {
    if (_matchedIds.contains(item.id)) return;
    HapticFeedback.selectionClick();
    setState(() {
      _selectedWordId = _selectedWordId == item.id ? null : item.id;
      _wrongMatchId = null;
    });
  }

  void _tapPicture(VocabItem picItem) {
    if (_matchedIds.contains(picItem.id)) return;
    if (_selectedWordId == null) return;

    setState(() => _attempts++);

    if (_selectedWordId == picItem.id) {
      HapticFeedback.mediumImpact();
      setState(() {
        _matchedIds.add(picItem.id);
        _selectedWordId = null;
        _burstTrigger++;
      });
      if (_matchedIds.length == _pairs.length) _finish();
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _wrongMatchId = picItem.id;
        _shakeTrigger++;
      });
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        setState(() {
          _wrongMatchId = null;
          _selectedWordId = null;
        });
      });
    }
  }

  Future<void> _finish() async {
    _timer?.cancel();
    final score = _computeScore();
    final current = ref.read(topicProgressProvider(widget.topic.id));
    if (score > current.gameScore) {
      await ref
          .read(topicProgressProvider(widget.topic.id).notifier)
          .setSkillScore('game', score);
    }
    if (!mounted) return;
    setState(() => _phase = _Phase.result);
    if (score >= 70) setState(() => _burstTrigger++);
  }

  int _computeScore() {
    final extra = _attempts - _pairs.length;
    final atPen = (extra * 10).clamp(0, 60);
    final timePen = _elapsedSeconds > 30
        ? ((_elapsedSeconds - 30) * 2).clamp(0, 30)
        : 0;
    return (100 - atPen - timePen).clamp(0, 100);
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      topic: widget.topic,
      onBack: widget.onBack,
      burstTrigger: _burstTrigger,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _buildPhase(),
      ),
    );
  }

  Widget _buildPhase() {
    switch (_phase) {
      case _Phase.intro:
        return GameIntroCard(
          key: const ValueKey('intro'),
          topic: widget.topic,
          emoji: '🎮',
          title: 'Moslashtirish',
          description:
              'Ingliz so\'zini mos rasm bilan moslashtiring. Imkon qadar kamroq xato va tezroq bajaring!',
          rules: const [
            'Chap tomondagi so\'zni bosing',
            'O\'ng tomondan mos rasmni bosing',
            'To\'g\'ri bo\'lsa karta yo\'qoladi',
            '5 ta juftlikni toping',
          ],
          onStart: _startGame,
        );
      case _Phase.play:
        return _playBody();
      case _Phase.result:
        return GameResultCard(
          key: const ValueKey('result'),
          topic: widget.topic,
          score: _computeScore(),
          stats: [
            GameStat(emoji: '🎯', label: 'Urinish', value: '$_attempts'),
            GameStat(emoji: '✅', label: 'Juftlar', value: '${_pairs.length}'),
            GameStat(emoji: '⏱️', label: 'Vaqt', value: '${_elapsedSeconds}s'),
          ],
          onPlayAgain: _startGame,
          onDone: widget.onBack,
        );
    }
  }

  Widget _playBody() {
    final matched = _matchedIds.length;
    return Padding(
      key: const ValueKey('play'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
      child: Column(
        children: [
          Row(
            children: [
              _Chip(emoji: '✅', label: '$matched / ${_pairs.length}', color: Colors.green),
              const SizedBox(width: 8),
              _Chip(emoji: '🎯', label: 'Urinish: $_attempts', color: widget.topic.color),
              const SizedBox(width: 8),
              _Chip(emoji: '⏱️', label: '${_elapsedSeconds}s', color: Colors.blue),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: _pairs.isEmpty ? 0 : matched / _pairs.length,
              minHeight: 8,
              backgroundColor: widget.topic.color.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation(widget.topic.color),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Column(
                    title: 'So\'zlar',
                    items: _pairs,
                    matchedIds: _matchedIds,
                    isWordColumn: true,
                    selectedId: _selectedWordId,
                    wrongId: null,
                    topicColor: widget.topic.color,
                    shakeTrigger: _shakeTrigger,
                    onTap: _tapWord,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Column(
                    title: 'Rasmlar',
                    items: _shuffledPictures,
                    matchedIds: _matchedIds,
                    isWordColumn: false,
                    selectedId: null,
                    wrongId: _wrongMatchId,
                    topicColor: widget.topic.color,
                    shakeTrigger: _shakeTrigger,
                    onTap: _tapPicture,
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

class _Chip extends StatelessWidget {
  const _Chip({required this.emoji, required this.label, required this.color});
  final String emoji;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({
    required this.title,
    required this.items,
    required this.matchedIds,
    required this.isWordColumn,
    required this.selectedId,
    required this.wrongId,
    required this.topicColor,
    required this.shakeTrigger,
    required this.onTap,
  });

  final String title;
  final List<VocabItem> items;
  final Set<String> matchedIds;
  final bool isWordColumn;
  final String? selectedId;
  final String? wrongId;
  final Color topicColor;
  final int shakeTrigger;
  final ValueChanged<VocabItem> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Colors.black.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Column(
            children: items.map((item) {
              final matched = matchedIds.contains(item.id);
              final selected = selectedId == item.id;
              final wrong = wrongId == item.id;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _Card(
                    item: item,
                    isWord: isWordColumn,
                    matched: matched,
                    selected: selected,
                    wrong: wrong,
                    topicColor: topicColor,
                    shakeTrigger: shakeTrigger,
                    onTap: () => onTap(item),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _Card extends StatefulWidget {
  const _Card({
    required this.item,
    required this.isWord,
    required this.matched,
    required this.selected,
    required this.wrong,
    required this.topicColor,
    required this.shakeTrigger,
    required this.onTap,
  });

  final VocabItem item;
  final bool isWord;
  final bool matched;
  final bool selected;
  final bool wrong;
  final Color topicColor;
  final int shakeTrigger;
  final VoidCallback onTap;

  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> with SingleTickerProviderStateMixin {
  late final AnimationController _shakeC;
  int _lastShakeSeen = 0;

  @override
  void initState() {
    super.initState();
    _shakeC = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
  }

  @override
  void dispose() {
    _shakeC.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _Card oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.wrong &&
        !oldWidget.wrong &&
        widget.shakeTrigger != _lastShakeSeen) {
      _lastShakeSeen = widget.shakeTrigger;
      _shakeC.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color fg;

    if (widget.matched) {
      bg = Colors.green.shade50;
      border = Colors.green.shade400;
      fg = Colors.green.shade900;
    } else if (widget.wrong) {
      bg = Colors.red.shade50;
      border = Colors.red.shade400;
      fg = Colors.red.shade900;
    } else if (widget.selected) {
      bg = widget.topicColor.withValues(alpha: 0.18);
      border = widget.topicColor;
      fg = widget.topicColor;
    } else {
      bg = Colors.white;
      border = Colors.grey.shade300;
      fg = Colors.black87;
    }

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 300),
      opacity: widget.matched ? 0.6 : 1.0,
      child: AnimatedBuilder(
        animation: _shakeC,
        builder: (_, child) {
          final offset = _shakeC.value == 0
              ? 0.0
              : sin(_shakeC.value * 4 * pi) * 8 * (1 - _shakeC.value);
          return Transform.translate(offset: Offset(offset, 0), child: child);
        },
        child: BounceTap(
          onTap: widget.matched ? () {} : widget.onTap,
          scale: widget.matched ? 1.0 : 0.94,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border, width: 2),
              boxShadow: widget.selected || widget.wrong
                  ? [
                      BoxShadow(
                        color: border.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(8),
            child: widget.isWord
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.item.english,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: fg,
                      ),
                    ),
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.item.emoji,
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
