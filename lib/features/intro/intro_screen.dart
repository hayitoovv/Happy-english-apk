import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Kirish (onboarding) ekrani — "Happy English" rasmi bilan.
/// Ekranning istalgan joyiga bosilsa, asosiy mavzular ekraniga o'tadi.
class IntroScreen extends StatelessWidget {
  const IntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () => context.go('/welcome'),
        behavior: HitTestBehavior.opaque,
        child: Container(
          decoration: const BoxDecoration(
            // Rasm hoshiyasiga mos iliq krem fon (rasm to'liq ko'rinadi)
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFF9E6C2),
                Color(0xFFF2D29A),
              ],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/welcome_intro.png',
                    fit: BoxFit.contain,
                  ),
                ),
                // "Bosing" ishorasi — pastda yumshoq pulslanadigan matn
                const Align(
                  alignment: Alignment(0, 0.96),
                  child: _TapHint(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TapHint extends StatefulWidget {
  const _TapHint();

  @override
  State<_TapHint> createState() => _TapHintState();
}

class _TapHintState extends State<_TapHint>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.4, end: 1.0).animate(_c),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFF8B5A2B).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'Boshlash uchun bosing 👆',
          style: TextStyle(
            color: Color(0xFF8B5A2B),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
