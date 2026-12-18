import 'package:flutter/material.dart';

import '../../core/translations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/animations.dart';
import '../../core/config.dart';
import '../../core/enums.dart';
import '../../core/locale_controller.dart';
import '../../core/theme.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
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
    final users = ref.read(appProvider).users;
    final account = users.where((u) => u.role == role).cast<AppUser?>().firstOrNull ??
        MockData.users.firstWhere((u) => u.role == role);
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
    final locale = ref.watch(localeProvider);
    final switchingToEnglish = locale.languageCode == 'ar';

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
                  colors: [const Color(0xFF071B33), AppColors.navy, context.primary, AppColors.teal],
                  stops: const [0, 0.36, 0.72, 1],
                ),
              ),
            ),
          ),
          Positioned(top: -140, right: -110, child: _Glow(size: 360, color: Colors.white.withValues(alpha: 0.08))),
          Positioned(bottom: -170, left: -120, child: _Glow(size: 420, color: const Color(0xFFD52B1E).withValues(alpha: 0.12))),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _GridPainter()),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                child: Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(22),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => ref.read(localeProvider.notifier).toggle(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.language_rounded, size: 16, color: Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            switchingToEnglish ? 'English' : 'العربية',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: Colors.white),
                          ),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1020),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: AnimatedEnter(child: _BrandPanel(wide: true))),
                          const SizedBox(width: 44),
                          Expanded(child: AnimatedEnter(index: 1, child: _buildLoginCard(context))),
                        ],
                      )
                    : Column(
                        children: [
                          AnimatedEnter(child: _BrandPanel(wide: false)),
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
      elevation: 0,
      color: context.surfaceColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(color: Colors.white.withValues(alpha: context.isDark ? 0.12 : 0.35)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [context.primary, context.primary.withValues(alpha: 0.65)], begin: Alignment.topRight, end: Alignment.bottomLeft),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(color: context.primary.withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 5))],
                  ),
                  child: const Icon(Icons.login_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const AppText('تسجيل الدخول', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    AppText('اختر دورك ثم أدخل بيانات حسابك', style: TextStyle(fontSize: 12, color: context.mutedColor)),
                  ]),
                ),
              ]),
              const SizedBox(height: 18),
              AppText('اختر الدور', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.mutedColor)),
              const SizedBox(height: 8),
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
                    backgroundColor: color.withValues(alpha: 0.09),
                    showCheckmark: false,
                    side: BorderSide(color: color.withValues(alpha: selected ? 0 : 0.18)),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                    labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: selected ? Colors.white : color),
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
                textInputAction: TextInputAction.next,
                prefixIcon: const Icon(Icons.alternate_email_rounded, size: 19),
                validator: (v) => v == null || !v.contains('@') ? 'أدخل بريداً إلكترونياً صحيحاً' : null,
              ),
              AppTextField(
                label: 'كلمة المرور',
                controller: _password,
                obscure: _obscure,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 19),
                validator: (v) => v == null || v.length < 6 ? 'كلمة المرور 6 أحرف على الأقل' : null,
                suffix: IconButton(
                  tooltip: _obscure ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 19),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              if (_error != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(13), border: Border.all(color: AppColors.danger.withValues(alpha: 0.22))),
                  child: Row(children: [
                    const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: AppText(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 12, fontWeight: FontWeight.w600))),
                  ]),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.login_rounded, size: 19),
                    SizedBox(width: 8),
                    AppText('دخول'),
                  ]),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: context.inputFillColor, borderRadius: BorderRadius.circular(14), border: Border.all(color: context.borderColor)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: context.mutedColor),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: AppText(
                      'حساب الإدارة: admin@ci.edu.eg · كلمة المرور الافتراضية 123456. '
                      'جميع الحسابات التجريبية تستخدم 123456 ويمكن تغيير كلمة المرور من الملف الشخصي. '
                      'البيانات محفوظة محلياً على الجهاز.',
                      style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.55),
                    ),
                  ),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  final bool wide;

  const _BrandPanel({required this.wide});

  @override
  Widget build(BuildContext context) {
    final compactBrand = !wide && MediaQuery.sizeOf(context).width < 380;
    return Column(
      crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          width: compactBrand ? 74 : 88,
          height: compactBrand ? 74 : 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 22, offset: const Offset(0, 10)),
              BoxShadow(color: const Color(0xFFD41C24).withValues(alpha: 0.25), blurRadius: 28, spreadRadius: 2),
            ],
          ),
          child: Image.asset(
            'assets/images/cic_emblem.png',
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (context, error, stackTrace) => Container(
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.account_balance_rounded, color: AppColors.navy, size: 36),
            ),
          ),
        ),
        SizedBox(height: wide ? 22 : 14),
        const AppText(AppConfig.appName, style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white), textAlign: TextAlign.center),
        const SizedBox(height: 4),
        const AppText(AppConfig.appNameEn, style: TextStyle(fontSize: 15, color: Colors.white70, letterSpacing: 1), textAlign: TextAlign.center),
        SizedBox(height: wide ? 18 : 10),
        const AppText(AppConfig.tagline, style: TextStyle(fontSize: 17, color: Colors.white, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
        if (wide) ...[
          const SizedBox(height: 28),
          _feature(Icons.school_outlined, 'الطلاب: جداول ودرجات ومدفوعات وملازم'),
          _feature(Icons.menu_book_outlined, 'الدكاترة: امتحانات وحلول وملازم'),
          _feature(Icons.account_balance_wallet_outlined, 'المالي والإدارة: فواتير وتقارير وإعلانات'),
          _feature(Icons.auto_awesome, 'مساعد ذكي مجاني لكل مستخدم'),
        ],
      ],
    );
  }

  Widget _feature(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(9)),
                child: Icon(icon, color: Colors.white, size: 17),
              ),
              const SizedBox(width: 11),
              Expanded(child: AppText(text, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600))),
            ],
          ),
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

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 1;
    const step = 44.0;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
