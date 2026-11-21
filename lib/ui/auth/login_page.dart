import 'package:flutter/material.dart';

import '../../core/translations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/animations.dart';
import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../data/mock_data.dart';
import '../../state/app_controller.dart';
import '../common/widgets.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController(text: '123456');
  AppRole _role = AppRole.student;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _pickDemo(AppRole role) {
    final account = MockData.users.firstWhere((u) => u.role == role);
    setState(() {
      _role = role;
      _email.text = account.email;
      _password.text = AppConfig.demoPasswords[role] ?? '123456';
      _error = null;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final error = ref.read(appProvider.notifier).login(_email.text, _password.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 950;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedContainer(
              duration: AppMotion.slow,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [AppColors.navy, context.primary, AppColors.teal],
                ),
              ),
            ),
          ),
          Positioned(top: -120, right: -100, child: _Glow(size: 340, color: Colors.white.withValues(alpha: 0.08))),
          Positioned(bottom: -150, left: -110, child: _Glow(size: 380, color: Colors.white.withValues(alpha: 0.07))),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Expanded(child: AnimatedEnter(child: _BrandPanel())),
                          const SizedBox(width: 40),
                          Expanded(child: AnimatedEnter(index: 1, child: _buildLoginCard(context))),
                        ],
                      )
                    : Column(
                        children: [
                          const AnimatedEnter(child: _BrandPanel()),
                          const SizedBox(height: 22),
                          AnimatedEnter(index: 1, child: _buildLoginCard(context)),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginCard(BuildContext context) {
    return Card(
      elevation: 14,
      shadowColor: Colors.black.withValues(alpha: 0.22),
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [context.primary, context.primary.withValues(alpha: 0.55)]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.login_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                const Expanded(child: AppText('تسجيل الدخول', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700))),
              ]),
              const SizedBox(height: 10),
              const AppText('اختر دورك ثم أدخل بيانات حسابك', style: TextStyle(fontSize: 12.5, color: AppColors.muted)),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppRole.values.map((role) {
                  final selected = role == _role;
                  final color = AppColors.roleColor(role);
                  return ChoiceChip(
                    label: AppText(role.label),
                    avatar: Icon(role.icon, size: 16, color: selected ? Colors.white : color),
                    selected: selected,
                    selectedColor: color,
                    backgroundColor: color.withValues(alpha: 0.08),
                    showCheckmark: false,
                    labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: selected ? Colors.white : color),
                    onSelected: (_) => _pickDemo(role),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: 'البريد الإلكتروني',
                controller: _email,
                hint: 'name@ci.edu.eg',
                keyboard: TextInputType.emailAddress,
                validator: (v) => v == null || !v.contains('@') ? 'أدخل بريداً إلكترونياً صحيحاً' : null,
              ),
              AppTextField(
                label: 'كلمة المرور',
                controller: _password,
                obscure: _obscure,
                validator: (v) => v == null || v.length < 6 ? 'كلمة المرور 6 أحرف على الأقل' : null,
                suffix: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              if (_error != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(10)),
                  child: AppText(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(onPressed: _submit, child: const AppText('دخول')),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
                child: const AppText(
                  'وضع تجريبي: جميع الحسابات تستخدم كلمة المرور 123456. '
                  'البيانات محفوظة محلياً على الجهاز وجاهزة للربط بـ Firebase.',
                  style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.account_balance_rounded, color: Colors.white, size: 34),
        ),
        const SizedBox(height: 22),
        const AppText(AppConfig.appName, style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white)),
        const SizedBox(height: 4),
        const AppText(AppConfig.appNameEn, style: TextStyle(fontSize: 15, color: Colors.white70, letterSpacing: 1)),
        const SizedBox(height: 18),
        const AppText(AppConfig.tagline, style: TextStyle(fontSize: 17, color: Colors.white, fontWeight: FontWeight.w600)),
        const SizedBox(height: 26),
        _feature(Icons.school_outlined, 'الطلاب: جداول ودرجات ومدفوعات وملازم'),
        _feature(Icons.menu_book_outlined, 'الدكاترة: امتحانات وحلول وملازم'),
        _feature(Icons.account_balance_wallet_outlined, 'المالي والإدارة: فواتير وتقارير وإعلانات'),
        _feature(Icons.auto_awesome, 'مساعد ذكي مجاني لكل مستخدم'),
      ],
    );
  }

  Widget _feature(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(child: AppText(text, style: const TextStyle(color: Colors.white, fontSize: 13.5))),
          ],
        ),
      );
}

class _Glow extends StatelessWidget {
  final double size;
  final Color color;

  const _Glow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(blurRadius: 80, color: color)]),
    );
  }
}
