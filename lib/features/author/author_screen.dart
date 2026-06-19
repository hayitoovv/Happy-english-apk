import 'package:flutter/material.dart';

import '../../shared/widgets/playful_background.dart';

/// "Dastur muallifi" — ilova muallifi haqidagi zamonaviy sahifa.
///
/// Muallif ma'lumotlari shu yerda saqlanadi. O'zgartirish kerak bo'lsa,
/// pastdagi [_AuthorInfo] qiymatlarini tahrirlang.
class AuthorScreen extends StatelessWidget {
  const AuthorScreen({super.key});

  // ---- Muallif ma'lumotlari ----
  static const _info = _AuthorInfo(
    fullName: 'Komolova Iqbola Adhamovna',
    badges: ['Doktarant', "O'qituvchi"],
    degree: 'Tayanch doktarant',
    workplace: 'Sharof Rashidov nomidagi Samarqand davlat universiteti',
    position: "Ingliz tili o'qituvchisi",
    photoAsset: 'assets/images/author.jpg',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dastur muallifi'),
      ),
      body: PlayfulBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              _HeroCard(info: _info),
              const SizedBox(height: 16),
              _InfoCard(
                rows: [
                  _InfoRow(
                    icon: Icons.school_rounded,
                    iconColor: const Color(0xFF4361EE),
                    label: 'Ilmiy daraja',
                    value: _info.degree,
                  ),
                  _InfoRow(
                    icon: Icons.account_balance_rounded,
                    iconColor: const Color(0xFF06A77D),
                    label: 'Ish joyi',
                    value: _info.workplace,
                  ),
                  _InfoRow(
                    icon: Icons.workspace_premium_rounded,
                    iconColor: const Color(0xFFE6A100),
                    label: 'Lavozim',
                    value: _info.position,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthorInfo {
  final String fullName;
  final List<String> badges;
  final String degree;
  final String workplace;
  final String position;
  final String? photoAsset;

  const _AuthorInfo({
    required this.fullName,
    required this.badges,
    required this.degree,
    required this.workplace,
    required this.position,
    required this.photoAsset,
  });
}

// --------- Zamonaviy profil kartochkasi (banner + foto + ism) ---------

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.info});
  final _AuthorInfo info;

  // Zamonaviy gradient — yangi ko'k-binafsha ohang
  static const _grad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4361EE), Color(0xFF4CC9F0)],
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4361EE).withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Column(
          children: [
            // Banner + overlapping avatar
            SizedBox(
              height: 156,
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 96,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(gradient: _grad),
                      child: _BannerDecoration(),
                    ),
                  ),
                  Positioned(
                    top: 36,
                    left: 0,
                    right: 0,
                    child: Center(child: _Avatar(info: info)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
              child: Column(
                children: [
                  Text(
                    info.fullName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF1A1A2E),
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      for (final b in info.badges) _Badge(text: b),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Banner ustidagi yumshoq dekorativ doiralar (zamonaviy ko'rinish uchun).
class _BannerDecoration extends StatelessWidget {
  const _BannerDecoration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned(
          top: -30,
          right: -10,
          child: _circle(80, 0.12),
        ),
        Positioned(
          top: 30,
          left: -20,
          child: _circle(70, 0.10),
        ),
      ],
    );
  }

  Widget _circle(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      );
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.info});
  final _AuthorInfo info;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      // Tashqi gradient halqa
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4361EE), Color(0xFF4CC9F0)],
        ),
      ),
      padding: const EdgeInsets.all(4),
      child: Container(
        // Oq ichki halqa
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
        ),
        padding: const EdgeInsets.all(3),
        child: ClipOval(
          child: info.photoAsset != null
              // Fotoni biroz kattalashtirib, yuzni markazga keltiramiz.
              ? Transform.translate(
                  offset: const Offset(-9, -3),
                  child: Transform.scale(
                    scale: 1.2,
                    child: Image.asset(info.photoAsset!, fit: BoxFit.cover),
                  ),
                )
              : _Initials(name: info.fullName),
        ),
      ),
    );
  }
}

/// Foto bo'lmaganda ism bosh harflarini ko'rsatadi (masalan "KI").
class _Initials extends StatelessWidget {
  const _Initials({required this.name});
  final String name;

  String get _letters {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts[0].characters.first + parts[1].characters.first)
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      color: const Color(0xFFEAF0FF),
      child: Text(
        _letters,
        style: const TextStyle(
          color: Color(0xFF4361EE),
          fontSize: 42,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF4361EE).withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF4361EE),
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// --------- Ma'lumot qatorlari kartochkasi ---------

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.rows});
  final List<_InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      children.add(rows[i]);
      if (i != rows.length - 1) {
        children.add(
          Divider(
            height: 26,
            thickness: 1,
            color: Colors.black.withValues(alpha: 0.05),
          ),
        );
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.black.withValues(alpha: 0.40),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: Color(0xFF1A1A2E),
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
