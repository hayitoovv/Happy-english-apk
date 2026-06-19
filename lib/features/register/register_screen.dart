import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/theme/edu_palette.dart';
import '../../shared/widgets/suzani_stripe.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _surnameCtrl = TextEditingController();
  final _schoolCtrl = TextEditingController();
  String? _grade;

  static const _grades = ['4-A', '4-B', '4-D'];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _surnameCtrl.dispose();
    _schoolCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_grade == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sinfni tanlang')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: EduPalette.cardGreen,
        content: Text(
          'Xush kelibsiz, ${_nameCtrl.text.trim()}! 🎉',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) context.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SuzaniStripe(height: 8),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: EduPalette.blueDark),
                  ),
                  const Expanded(
                    child: Text(
                      'Ro\'yxatdan O\'tish',
                      style: TextStyle(
                        color: EduPalette.blueDark,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const Text('🇺🇿', style: TextStyle(fontSize: 20)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: EduPalette.cream,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: EduPalette.gold.withValues(alpha: 0.5),
                          ),
                        ),
                        child: const Row(
                          children: [
                            Text('🎓', style: TextStyle(fontSize: 26)),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'O\'quvchi ma\'lumotlarini to\'ldiring. Bu bilan sizning darslaringiz saqlab boriladi.',
                                style: TextStyle(
                                  color: EduPalette.blueDark,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _Field(
                        label: 'Ism',
                        hint: 'Masalan: Ali',
                        icon: Icons.person_outline,
                        controller: _nameCtrl,
                      ),
                      const SizedBox(height: 14),
                      _Field(
                        label: 'Familiya',
                        hint: 'Masalan: Karimov',
                        icon: Icons.badge_outlined,
                        controller: _surnameCtrl,
                      ),
                      const SizedBox(height: 14),
                      _Field(
                        label: 'Maktab',
                        hint: 'Masalan: 15-maktab',
                        icon: Icons.school_outlined,
                        controller: _schoolCtrl,
                      ),
                      const SizedBox(height: 14),
                      _GradeDropdown(
                        value: _grade,
                        items: _grades,
                        onChanged: (v) => setState(() => _grade = v),
                      ),
                      const SizedBox(height: 28),
                      Material(
                        color: EduPalette.blueDark,
                        borderRadius: BorderRadius.circular(12),
                        elevation: 6,
                        shadowColor:
                            EduPalette.blueDark.withValues(alpha: 0.4),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: _submit,
                          child: Container(
                            height: 52,
                            alignment: Alignment.center,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Ro\'yxatdan O\'tish',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: EduPalette.goldLight,
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SuzaniStripe(height: 8),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
  });
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: (v) =>
          (v == null || v.trim().isEmpty) ? 'Maydon bo\'sh bo\'lmasin' : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: EduPalette.blueMid),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: EduPalette.blueDark, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
        labelStyle: const TextStyle(
          color: EduPalette.blueDark,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _GradeDropdown extends StatelessWidget {
  const _GradeDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      items: items
          .map((g) => DropdownMenuItem(
                value: g,
                child: Text(g,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: EduPalette.blueDark,
                    )),
              ))
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: 'Sinf',
        prefixIcon: const Icon(Icons.class_outlined,
            color: EduPalette.blueMid),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: EduPalette.blueDark, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
        labelStyle: const TextStyle(
          color: EduPalette.blueDark,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
