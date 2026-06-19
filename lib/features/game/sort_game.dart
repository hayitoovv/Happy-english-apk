import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/progress_repository.dart';
import '../../data/games/game_types.dart';
import '../../data/games/house_sort.dart';
import '../../data/games/school_sort.dart';
import '../../shared/models/topic.dart';
import 'game_shell.dart';

enum _Phase { intro, play, result }

class SortGame extends ConsumerStatefulWidget {
  const SortGame({super.key, required this.topic, required this.onBack});
  final Topic topic;
  final VoidCallback onBack;

  @override
  ConsumerState<SortGame> createState() => _SortGameState();
}

class _SortGameState extends ConsumerState<SortGame> {
  _Phase _phase = _Phase.intro;
  late SortGameData _data;
  int _burstTrigger = 0;
  String? _shakingCategoryId;
  int _shakeTrigger = 0;
  String? _draggingItemId;
  // Map of itemId → categoryId where it was placed correctly.
  final Map<String, String> _placed = {};
  int _attempts = 0;
  DateTime? _startedAt;
  Timer? _timer;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _data = _dataFor(widget.topic.id);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  SortGameData _dataFor(String topicId) {
    switch (topicId) {
      case 'school':
        return schoolSortGame;
      case 'house':
        return houseSortGame;
      default:
        return schoolSortGame;
    }
  }

  void _startGame() {
    _placed.clear();
    _shakingCategoryId = null;
    _draggingItemId = null;
    _attempts = 0;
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

  void _onDrop(SortItem item, SortCategory cat) {
    setState(() => _attempts++);
    if (item.correctCategory == cat.id) {
      HapticFeedback.mediumImpact();
      setState(() {
        _placed[item.id] = cat.id;
        _burstTrigger++;
        _draggingItemId = null;
      });
      if (_placed.length == _data.items.length) _finish();
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _shakingCategoryId = cat.id;
        _shakeTrigger++;
        _draggingItemId = null;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        setState(() => _shakingCategoryId = null);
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
    final extra = _attempts - _data.items.length;
    final atPen = (extra * 8).clamp(0, 60);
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
          emoji: '📦',
          title: _data.title,
          description: _data.titleUz,
          rules: const [
            'Yuqoridagi buyumni barmog\'ingiz bilan bosib ushlang',
            'Uni mos kategoriyaga sudrab olib boring',
            'To\'g\'ri joyga qo\'ysangiz yashil, xato bo\'lsa qizil',
            'Barcha buyumlarni joylashtiring',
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
                emoji: '📦', label: 'Buyumlar', value: '${_data.items.length}'),
            GameStat(
                emoji: '⏱️', label: 'Vaqt', value: '${_elapsedSeconds}s'),
          ],
          onPlayAgain: _startGame,
          onDone: widget.onBack,
        );
    }
  }

  Widget _playBody() {
    final placedCount = _placed.length;
    final total = _data.items.length;
    final remaining =
        _data.items.where((i) => !_placed.containsKey(i.id)).toList();
    final isDragging = _draggingItemId != null;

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
          const SizedBox(height: 12),
          // Items tray (drag sources)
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
                Row(
                  children: [
                    const Text('🎒', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 6),
                    Text(
                      isDragging
                          ? 'Mos kategoriyaga qo\'ying...'
                          : 'Buyumni bosib ushlang va sudrang',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isDragging
                            ? widget.topic.color
                            : Colors.black.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                remaining.isEmpty
                    ? SizedBox(
                        height: 60,
                        child: Center(
                          child: Text(
                            'Hamma buyum joylashtirildi 🎉',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: remaining.map((item) {
                          return _DraggableItem(
                            item: item,
                            isDraggingThis: _draggingItemId == item.id,
                            topicColor: widget.topic.color,
                            onDragStarted: () => setState(
                                () => _draggingItemId = item.id),
                            onDragEndNoAccept: () => setState(
                                () => _draggingItemId = null),
                          );
                        }).toList(),
                      ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Categories (drop targets)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _data.categories.asMap().entries.map((entry) {
                final i = entry.key;
                final cat = entry.value;
                final itemsIn = _data.items
                    .where((item) => _placed[item.id] == cat.id)
                    .toList();
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: i < _data.categories.length - 1 ? 8 : 0,
                    ),
                    child: _CategoryDropTarget(
                      category: cat,
                      items: itemsIn,
                      isShaking: _shakingCategoryId == cat.id,
                      shakeTrigger: _shakeTrigger,
                      isDragActive: isDragging,
                      topicColor: widget.topic.color,
                      onAccept: (item) => _onDrop(item, cat),
                    ),
                  ),
                );
              }).toList(),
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

class _DraggableItem extends StatelessWidget {
  const _DraggableItem({
    required this.item,
    required this.isDraggingThis,
    required this.topicColor,
    required this.onDragStarted,
    required this.onDragEndNoAccept,
  });

  final SortItem item;
  final bool isDraggingThis;
  final Color topicColor;
  final VoidCallback onDragStarted;
  final VoidCallback onDragEndNoAccept;

  Widget _card({
    double scale = 1.0,
    bool isGhost = false,
    bool withShadow = false,
  }) {
    return Transform.scale(
      scale: scale,
      child: Opacity(
        opacity: isGhost ? 0.35 : 1.0,
        child: Container(
          width: 90,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: topicColor.withValues(alpha: 0.4),
              width: 2,
            ),
            boxShadow: withShadow
                ? [
                    BoxShadow(
                      color: topicColor.withValues(alpha: 0.45),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(item.emoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(height: 4),
              Text(
                item.english,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LongPressDraggable<SortItem>(
      data: item,
      delay: const Duration(milliseconds: 120),
      hapticFeedbackOnStart: true,
      onDragStarted: onDragStarted,
      onDraggableCanceled: (_, _) => onDragEndNoAccept(),
      feedback: Material(
        color: Colors.transparent,
        child: _card(scale: 1.15, withShadow: true),
      ),
      childWhenDragging: _card(isGhost: true),
      child: _card(),
    );
  }
}

class _CategoryDropTarget extends StatefulWidget {
  const _CategoryDropTarget({
    required this.category,
    required this.items,
    required this.isShaking,
    required this.shakeTrigger,
    required this.isDragActive,
    required this.topicColor,
    required this.onAccept,
  });

  final SortCategory category;
  final List<SortItem> items;
  final bool isShaking;
  final int shakeTrigger;
  final bool isDragActive;
  final Color topicColor;
  final ValueChanged<SortItem> onAccept;

  @override
  State<_CategoryDropTarget> createState() => _CategoryDropTargetState();
}

class _CategoryDropTargetState extends State<_CategoryDropTarget>
    with SingleTickerProviderStateMixin {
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
  void didUpdateWidget(covariant _CategoryDropTarget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isShaking &&
        !oldWidget.isShaking &&
        widget.shakeTrigger != _lastShakeSeen) {
      _lastShakeSeen = widget.shakeTrigger;
      _shakeC.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DragTarget<SortItem>(
      onAcceptWithDetails: (details) => widget.onAccept(details.data),
      builder: (context, candidateData, rejectedData) {
        final isHovering = candidateData.isNotEmpty;
        Color bg;
        Color border;
        double borderWidth;

        if (widget.isShaking) {
          bg = Colors.red.shade50;
          border = Colors.red.shade400;
          borderWidth = 3;
        } else if (isHovering) {
          bg = widget.topicColor.withValues(alpha: 0.2);
          border = widget.topicColor;
          borderWidth = 3;
        } else if (widget.isDragActive) {
          bg = widget.topicColor.withValues(alpha: 0.06);
          border = widget.topicColor.withValues(alpha: 0.5);
          borderWidth = 2;
        } else {
          bg = Colors.white;
          border = Colors.grey.shade300;
          borderWidth = 2;
        }

        return AnimatedBuilder(
          animation: _shakeC,
          builder: (_, child) {
            final offset = _shakeC.value == 0
                ? 0.0
                : sin(_shakeC.value * 4 * pi) * 8 * (1 - _shakeC.value);
            return Transform.translate(
              offset: Offset(offset, 0),
              child: child,
            );
          },
          child: AnimatedScale(
            scale: isHovering ? 1.04 : 1.0,
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: border, width: borderWidth),
                boxShadow: isHovering
                    ? [
                        BoxShadow(
                          color: widget.topicColor.withValues(alpha: 0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  Text(
                    widget.category.emoji,
                    style: const TextStyle(fontSize: 34),
                  ),
                  Text(
                    widget.category.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: isHovering
                          ? widget.topicColor
                          : Colors.black87,
                    ),
                  ),
                  Text(
                    widget.category.labelUz,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.black.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: widget.items.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: DottedBorderBox(
                                color: isHovering
                                    ? widget.topicColor
                                    : Colors.grey.shade300,
                                child: Text(
                                  isHovering
                                      ? '⬇️ Qo\'ying'
                                      : 'Bu yerga',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isHovering
                                        ? widget.topicColor
                                        : Colors.grey.shade500,
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            child: Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              alignment: WrapAlignment.center,
                              children: widget.items.map((item) {
                                return Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.green.shade300,
                                    ),
                                  ),
                                  child: Text(
                                    item.emoji,
                                    style: const TextStyle(fontSize: 22),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class DottedBorderBox extends StatelessWidget {
  const DottedBorderBox({
    super.key,
    required this.child,
    required this.color,
  });

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DottedBorderPainter(color: color),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: child,
      ),
    );
  }
}

class _DottedBorderPainter extends CustomPainter {
  _DottedBorderPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    const dashWidth = 4.0;
    const dashSpace = 3.0;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size,
        const Radius.circular(10),
      ));

    final dashedPath = Path();
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        dashedPath.addPath(
          metric.extractPath(distance, distance + dashWidth),
          Offset.zero,
        );
        distance += dashWidth + dashSpace;
      }
    }
    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant _DottedBorderPainter old) =>
      old.color != color;
}
