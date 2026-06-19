import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/topics/topics_registry.dart';
import '../../shared/models/topic.dart';
import '../../shared/theme/edu_palette.dart';
import '../../shared/widgets/suzani_stripe.dart';
import '../../shared/widgets/topic_lottie.dart';
import '../../core/storage/progress_repository.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: EduPalette.cream,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: const SuzaniStripe(height: 12)),
          SliverToBoxAdapter(child: _HeroBanner()),
          SliverToBoxAdapter(child: const SuzaniStripe(height: 14)),
          SliverToBoxAdapter(child: _CarpetSection(context: context)),
          SliverToBoxAdapter(child: _Footer()),
        ],
      ),
    );
  }
}

// --------- Carpet-backed topic section ---------

class _CarpetSection extends StatelessWidget {
  const _CarpetSection({required this.context});
  final BuildContext context;

  @override
  Widget build(BuildContext _) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/carpet_pattern.png'),
          repeat: ImageRepeat.repeat,
          opacity: 0.1,
        ),
      ),
      child: Stack(
        children: [
          // Cream wash on top of the pattern so cards pop
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      EduPalette.cream.withValues(alpha: 0.55),
                      EduPalette.cream.withValues(alpha: 0.25),
                      EduPalette.cream.withValues(alpha: 0.55),
                    ],
                    stops: const [0, 0.5, 1],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: Column(
              children: [
                const _SectionTitle(),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: allTopics.length,
                  itemBuilder: (_, i) => _TopicCard(
                    topic: allTopics[i],
                    onTap: () =>
                        context.push('/topic/${allTopics[i].id}'),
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

// --------- Hero banner ---------

class _HeroBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/hero_banner.png',
      fit: BoxFit.fitWidth,
      width: double.infinity,
    );
  }
}

// --------- Section title ---------

class _SectionTitle extends StatelessWidget {
  const _SectionTitle();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Text(
          'O\'rganish Mavzulari',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w900,
            color: EduPalette.blueDark,
            letterSpacing: 0.3,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Barcha ko\'nikmalarda mukammallikka erishing',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF666666),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// --------- Topic card ---------

class _TopicCard extends ConsumerWidget {
  const _TopicCard({required this.topic, required this.onTap});
  final Topic topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(topicProgressProvider(topic.id));
    final vocabTotal = topic.vocabulary.length;
    final vocabLearned = progress.learnedVocab.length;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 4,
      shadowColor: topic.color.withValues(alpha: 0.25),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Top colored bar (5dp)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 5,
                child: ColoredBox(color: topic.color),
              ),
              // Corner decoration
              Positioned(
                top: 10,
                right: 10,
                child: Text(
                  '◈',
                  style: TextStyle(
                    color: topic.color.withValues(alpha: 0.2),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          color: topic.color.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: TopicLottie(
                            topicId: topic.id,
                            fallbackEmoji: topic.emoji,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      topic.titleUz.toUpperCase(),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: topic.color,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.4,
                      ),
                    ),
                    Text(
                      topic.title.toUpperCase(),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF888888),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: vocabTotal == 0
                            ? 0
                            : vocabLearned / vocabTotal,
                        minHeight: 4,
                        backgroundColor:
                            topic.color.withValues(alpha: 0.15),
                        valueColor: AlwaysStoppedAnimation(topic.color),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$vocabLearned / $vocabTotal so\'z',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF888888),
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedIconCircle extends StatefulWidget {
  const _AnimatedIconCircle({required this.color, required this.emoji});
  final Color color;
  final String emoji;

  @override
  State<_AnimatedIconCircle> createState() => _AnimatedIconCircleState();
}

class _AnimatedIconCircleState extends State<_AnimatedIconCircle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _c,
            builder: (_, _) {
              return Transform.rotate(
                angle: _c.value * 2 * math.pi,
                child: CustomPaint(
                  size: const Size(64, 64),
                  painter: _DashedRingPainter(color: widget.color),
                ),
              );
            },
          ),
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: widget.color, width: 2),
            ),
            child: Text(
              widget.emoji,
              style: const TextStyle(fontSize: 26),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  _DashedRingPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 1;
    final paint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashCount = 24;
    const arcLength = 2 * math.pi / dashCount;
    for (int i = 0; i < dashCount; i++) {
      if (i.isEven) {
        final start = i * arcLength;
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          start,
          arcLength * 0.6,
          false,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRingPainter o) => o.color != color;
}

// --------- Footer ---------

class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            EduPalette.cream,
            Color(0xFFFBEDC7),
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(
        children: [
          // Gold divider line at top
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _sideLine(rightSide: false),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 10),
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: EduPalette.gold,
                  shape: BoxShape.circle,
                ),
              ),
              _sideLine(rightSide: true),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Happy English',
            style: TextStyle(
              color: EduPalette.blueDark,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '❖  ✦  ❖',
            style: TextStyle(
              color: EduPalette.gold,
              fontSize: 18,
              letterSpacing: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '4-Sinflar uchun maxsus ta\'lim platformasi',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: EduPalette.blueDark.withValues(alpha: 0.65),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🇺🇿', style: TextStyle(fontSize: 14)),
              const SizedBox(width: 6),
              Text(
                'O\'zbekiston bolalari uchun',
                style: TextStyle(
                  color: EduPalette.blueDark.withValues(alpha: 0.55),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const _AuthorCard(),
          // Kartochka tizim navigatsiya paneli ostida qolmasligi uchun
          // pastdan kartochka balandligicha bo'sh joy qoldiramiz.
          SizedBox(height: MediaQuery.of(context).padding.bottom + 84),
        ],
      ),
    );
  }

  Widget _sideLine({required bool rightSide}) {
    return Container(
      width: 50,
      height: 1.5,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: rightSide ? Alignment.centerLeft : Alignment.centerRight,
          end: rightSide ? Alignment.centerRight : Alignment.centerLeft,
          colors: const [
            Colors.transparent,
            EduPalette.gold,
          ],
        ),
      ),
    );
  }
}

// --------- "Dastur muallifi" card (footer) ---------

class _AuthorCard extends StatelessWidget {
  const _AuthorCard();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/author'),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: EduPalette.gold.withValues(alpha: 0.55),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: EduPalette.gold.withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // Avatar — author photo with a gold ring
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: EduPalette.goldLight, width: 2),
                ),
                child: ClipOval(
                  child: Transform.translate(
                    offset: const Offset(-4, -1),
                    child: Transform.scale(
                      scale: 1.22,
                      child: Image.asset(
                        'assets/images/author.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DASTUR MUALLIFI',
                      style: TextStyle(
                        color: EduPalette.gold.withValues(alpha: 0.95),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Komolova Iqbola Adhamovna',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: EduPalette.blueDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: EduPalette.gold.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: EduPalette.blueDark,
                  size: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
