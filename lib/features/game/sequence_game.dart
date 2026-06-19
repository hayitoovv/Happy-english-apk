import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/progress_repository.dart';
import '../../data/games/daily_routines_sequence.dart';
import '../../data/games/game_types.dart';
import '../../shared/models/topic.dart';
import '../../shared/widgets/bounce_tap.dart';
import 'game_shell.dart';

enum _Phase { intro, play, result }

const int _itemsPerRound = 6;

class SequenceGame extends ConsumerStatefulWidget {
  const SequenceGame({super.key, required this.topic, required this.onBack});
  final Topic topic;
  final VoidCallback onBack;

  @override
  ConsumerState<SequenceGame> createState() => _SequenceGameState();
}

class _SequenceGameState extends ConsumerState<SequenceGame> {
  _Phase _phase = _Phase.intro;
  late SequenceGameData _data;
  // Items for this round, sorted by correct order.
  List<SequenceItem> _round = [];
  // Scrambled items for the tray.
  List<SequenceItem> _tray = [];
  // Ids of items placed in order.
  final List<String> _placed = [];
  int _burstTrigger = 0;
  int _shakeTrigger = 0;
  int _wrongSlotIndex = -1;
  int _attempts = 0;
  DateTime? _startedAt;
  Timer? _timer;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _data = dailyRoutinesSequenceGame;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startGame() {
    final rng = Random();
    final shuffled = List<SequenceItem>.from(_data.items)..shuffle(rng);
    _round = shuffled.take(_itemsPerRound).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    _tray = List<SequenceItem>.from(_round)..shuffle(rng);
    _placed.clear();
    _attempts = 0;
    _wrongSlotIndex = -1;
    _elapsedSeconds = 0;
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

  void _tapItem(SequenceItem item) {
    if (_placed.contains(item.id)) return;

    setState(() => _attempts++);

    final nextSlotIndex = _placed.length;
    final expected = _round[nextSlotIndex];

    if (item.id == expected.id) {
      HapticFeedback.mediumImpact();
      setState(() {
        _placed.add(item.id);
        _burstTrigger++;
      });
      if (_placed.length == _round.length) _finish();
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _wrongSlotIndex = nextSlotIndex;
        _shakeTrigger++;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        setState(() => _wrongSlotIndex = -1);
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
    final extra = _attempts - _round.length;
    final atPen = (extra * 12).clamp(0, 60);
    final timePen = _elapsedSeconds > 45
        ? ((_elapsedSeconds - 45) * 2).clamp(0, 30)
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
          emoji: '🔢',
          title: _data.title,
          description: _data.titleUz,
          rules: const [
            'Kundalik ishlar tartibi bo\'yicha ',
            'Birinchi ishdan boshlab tanlang',
            'To\'g\'ri tartib — 1, 2, 3, 4, 5, 6',
            'Xato tanlasangiz qizil rangda ko\'rsatiladi',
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
            GameStat(
                emoji: '✅', label: 'Juftlar', value: '${_round.length}'),
            GameStat(emoji: '⏱️', label: 'Vaqt', value: '${_elapsedSeconds}s'),
          ],
          onPlayAgain: _startGame,
          onDone: widget.onBack,
        );
    }
  }

  Widget _playBody() {
    final placedCount = _placed.length;
    final total = _round.length;

    return Padding(
      key: const ValueKey('play'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
      child: Column(
        children: [
          Row(
            children: [
              _Chip(
                emoji: '✅',
                label: '$placedCount / $total',
                color: Colors.green,
              ),
              const SizedBox(width: 8),
              _Chip(
                emoji: '🎯',
                label: 'Urinish: $_attempts',
                color: widget.topic.color,
              ),
              const SizedBox(width: 8),
              _Chip(
                emoji: '⏱️',
                label: '${_elapsedSeconds}s',
                color: Colors.blue,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : placedCount / total,
              minHeight: 8,
              backgroundColor: widget.topic.color.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation(widget.topic.color),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Column(
              children: [
                const Row(
                  children: [
                    Text('🔢', style: TextStyle(fontSize: 18)),
                    SizedBox(width: 6),
                    Text(
                      'To\'g\'ri tartibda joylashtiring',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 96,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: total,
                    separatorBuilder: (_, i) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: Colors.grey.shade400,
                        ),
                      );
                    },
                    itemBuilder: (_, i) {
                      final filled = i < _placed.length;
                      final isWrong = i == _wrongSlotIndex;
                      final isNext = i == _placed.length && !isWrong;
                      final item = filled
                          ? _round.firstWhere((x) => x.id == _placed[i])
                          : null;
                      return _Slot(
                        index: i + 1,
                        item: item,
                        filled: filled,
                        isWrong: isWrong,
                        isNext: isNext,
                        topicColor: widget.topic.color,
                        shakeTrigger: _shakeTrigger,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text('👆', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Text(
                        'Tanlang',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.black.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.9,
                      children: _tray.map((item) {
                        return _TrayItem(
                          item: item,
                          placed: _placed.contains(item.id),
                          topicColor: widget.topic.color,
                          onTap: () => _tapItem(item),
                        );
                      }).toList(),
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
            style: TextStyle(
                color: color, fontWeight: FontWeight.w800, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _Slot extends StatefulWidget {
  const _Slot({
    required this.index,
    required this.item,
    required this.filled,
    required this.isWrong,
    required this.isNext,
    required this.topicColor,
    required this.shakeTrigger,
  });

  final int index;
  final SequenceItem? item;
  final bool filled;
  final bool isWrong;
  final bool isNext;
  final Color topicColor;
  final int shakeTrigger;

  @override
  State<_Slot> createState() => _SlotState();
}

class _SlotState extends State<_Slot> with SingleTickerProviderStateMixin {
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
  void didUpdateWidget(covariant _Slot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isWrong &&
        !oldWidget.isWrong &&
        widget.shakeTrigger != _lastShakeSeen) {
      _lastShakeSeen = widget.shakeTrigger;
      _shakeC.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color numberColor;

    if (widget.filled) {
      bg = Colors.green.shade50;
      border = Colors.green.shade400;
      numberColor = Colors.green.shade700;
    } else if (widget.isWrong) {
      bg = Colors.red.shade50;
      border = Colors.red.shade400;
      numberColor = Colors.red.shade700;
    } else if (widget.isNext) {
      bg = widget.topicColor.withValues(alpha: 0.14);
      border = widget.topicColor;
      numberColor = widget.topicColor;
    } else {
      bg = Colors.grey.shade100;
      border = Colors.grey.shade300;
      numberColor = Colors.grey.shade500;
    }

    return AnimatedBuilder(
      animation: _shakeC,
      builder: (_, child) {
        final offset = _shakeC.value == 0
            ? 0.0
            : sin(_shakeC.value * 4 * pi) * 6 * (1 - _shakeC.value);
        return Transform.translate(offset: Offset(offset, 0), child: child);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 84,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border, width: 2),
          boxShadow: widget.isNext
              ? [
                  BoxShadow(
                    color: widget.topicColor.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: widget.filled && widget.item != null
            ? Padding(
                padding: const EdgeInsets.all(4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(widget.item!.emoji,
                        style: const TextStyle(fontSize: 32)),
                    Text(
                      widget.item!.english,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: numberColor,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${widget.index}',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: numberColor,
                    ),
                  ),
                  if (widget.isNext)
                    Text(
                      'keyingisi',
                      style: TextStyle(
                        fontSize: 10,
                        color: widget.topicColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _TrayItem extends StatelessWidget {
  const _TrayItem({
    required this.item,
    required this.placed,
    required this.topicColor,
    required this.onTap,
  });

  final SequenceItem item;
  final bool placed;
  final Color topicColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: placed ? 0.3 : 1.0,
      duration: const Duration(milliseconds: 300),
      child: BounceTap(
        onTap: placed ? () {} : onTap,
        scale: placed ? 1.0 : 0.94,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: placed ? Colors.grey.shade100 : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: placed ? Colors.grey.shade300 : topicColor.withValues(alpha: 0.4),
              width: 2,
            ),
            boxShadow: placed
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(item.emoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.english,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: placed ? Colors.grey.shade500 : Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
