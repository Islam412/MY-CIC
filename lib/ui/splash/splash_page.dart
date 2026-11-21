import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config.dart';
import '../../core/locale_controller.dart';
import '../../core/translations.dart';
import '../../state/app_controller.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> with TickerProviderStateMixin {
  Timer? _navigateTimer;
  late final AnimationController _main = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..forward();
  late final AnimationController _leaf = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  late final Animation<double> _fade = CurvedAnimation(parent: _main, curve: const Interval(0.25, 0.8, curve: Curves.easeOut));
  late final Animation<Offset> _slide = Tween(begin: const Offset(0, 0.18), end: Offset.zero)
      .animate(CurvedAnimation(parent: _main, curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic)));
  late final AnimationController _wave = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..repeat(reverse: true);
  late final Animation<double> _scale = Tween<double>(begin: 0.82, end: 1.0).animate(CurvedAnimation(parent: _main, curve: Curves.easeOutBack));
  late final Animation<double> _leafScale = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _leaf, curve: Curves.elasticOut));

  @override
  void initState() {
    super.initState();
    _navigateTimer = Timer(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      final loggedIn = ref.read(appProvider).currentUser != null;
      context.go(loggedIn ? '/dashboard' : '/login');
    });
  }

  @override
  void dispose() {
    _navigateTimer?.cancel();
    _main.dispose();
    _leaf.dispose();
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: appLocale.value.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: AnimatedBuilder(
          animation: _wave,
          builder: (context, child) => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [const Color(0xFF0B2545), const Color(0xFF133B63), const Color(0xFFD52B1E)],
                stops: [0, 0.62 - 0.06 * _wave.value, 1.35],
              ),
            ),
            child: child,
          ),
          child: Stack(children: [
            Positioned(
              top: -110,
              right: -130,
              child: _blurCircle(320, Colors.white.withValues(alpha: 0.09)),
            ),
            Positioned(
              bottom: -140,
              left: -120,
              child: _blurCircle(380, const Color(0xFFD52B1E).withValues(alpha: 0.22)),
            ),
            Center(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: ScaleTransition(
                    scale: _scale,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      SizedBox(
                        width: 260,
                        height: 178,
                        child: Stack(alignment: Alignment.center, children: [
                          AnimatedBuilder(animation: _wave, builder: (context, _) => CustomPaint(painter: _FlagPainter(_wave.value), child: const SizedBox.expand())),
                          ScaleTransition(
                            scale: _leafScale,
                            child: AnimatedBuilder(
                              animation: _wave,
                              builder: (context, _) => Transform.rotate(
                                angle: math.sin(_wave.value * math.pi * 2) * 0.012,
                                child: SizedBox(width: 150, height: 168, child: CustomPaint(painter: _CanadianEmblemPainter(_leaf.value, _wave.value))),
                              ),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: 22),
                      const AppText(AppConfig.appName, style: TextStyle(fontSize: 38, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5)),
                      const SizedBox(height: 4),
                      AppText(
                        appLocale.value.languageCode == 'en' ? 'Canadian Institute — Egypt' : 'المعهد الكندي — مصر',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFFE8C15A), letterSpacing: 2),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: 190,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            controller: _main,
                            minHeight: 4,
                            backgroundColor: Colors.white.withValues(alpha: 0.18),
                            valueColor: const AlwaysStoppedAnimation(Color(0xFFE8C15A)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const AppText('A Mari Usque Ad Mare · من البحر إلى البحر', style: TextStyle(fontSize: 10.5, color: Colors.white70, letterSpacing: 0.6)),
                    ]),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 34,
              left: 0,
              right: 0,
              child: Center(
                child: AppText(
                  appLocale.value.languageCode == 'en' ? 'Your institute, always with you' : 'معهدك، معك دائماً',
                  style: const TextStyle(fontSize: 11, color: Colors.white60),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Container _blurCircle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(blurRadius: 80, color: color)]),
      );
}

class _FlagPainter extends CustomPainter {
  final double t;

  const _FlagPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    paint.color = const Color(0xFFD52B1E);
    canvas.drawRect(Offset.zero & size, paint);
    paint.color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(size.width * 0.25, 0, size.width * 0.5, size.height), paint);
    paint.color = const Color(0xFFD52B1E);
    canvas.drawPath(_mapleLeafPath(Offset(size.width / 2, size.height * 0.5), size.height * 0.62), paint);

    final wave = Paint()
      ..shader = LinearGradient(
        colors: [Colors.transparent, Colors.white.withValues(alpha: 0.22), Colors.transparent],
        stops: [0, 0.5 + t * 0.3, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, wave);
  }

  @override
  bool shouldRepaint(_FlagPainter oldDelegate) => oldDelegate.t != t;
}

class _CanadianEmblemPainter extends CustomPainter {
  final double reveal;
  final double t;

  const _CanadianEmblemPainter(this.reveal, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final gold = const Color(0xFFE8C15A);
    final red = const Color(0xFFD52B1E);

    final shield = Path()
      ..moveTo(w * 0.19, h * 0.30)
      ..quadraticBezierTo(w * 0.19, h * 0.25, w * 0.24, h * 0.25)
      ..lineTo(w * 0.76, h * 0.25)
      ..quadraticBezierTo(w * 0.81, h * 0.25, w * 0.81, h * 0.30)
      ..lineTo(w * 0.81, h * 0.64)
      ..quadraticBezierTo(w * 0.81, h * 0.78, w * 0.5, h * 0.93)
      ..quadraticBezierTo(w * 0.19, h * 0.78, w * 0.19, h * 0.64)
      ..close();

    canvas.drawPath(shield, Paint()..color = red..isAntiAlias = true);
    canvas.save();
    canvas.clipPath(shield);
    canvas.drawRect(Rect.fromLTWH(w * 0.36, h * 0.2, w * 0.28, h * 0.8), Paint()..color = Colors.white);
    canvas.drawPath(_mapleLeafPath(Offset(w * 0.5, h * 0.56), h * 0.36), Paint()..color = red);
    for (final dx in [-0.28, 0.28]) {
      for (final dy in [0.36, 0.5, 0.64]) {
        canvas.drawCircle(Offset(w * (0.5 + dx), h * dy), 2.4, Paint()..color = gold);
      }
    }
    canvas.restore();
    canvas.drawPath(shield, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.6..color = gold);

    final crown = Path()
      ..moveTo(w * 0.33, h * 0.22)
      ..lineTo(w * 0.36, h * 0.10)
      ..lineTo(w * 0.43, h * 0.17)
      ..lineTo(w * 0.5, h * 0.06)
      ..lineTo(w * 0.57, h * 0.17)
      ..lineTo(w * 0.64, h * 0.10)
      ..lineTo(w * 0.67, h * 0.22)
      ..close();
    canvas.drawPath(crown, Paint()..color = gold);
    canvas.drawRect(Rect.fromLTWH(w * 0.32, h * 0.21, w * 0.36, h * 0.035), Paint()..color = gold);

    final ribbonY = h * 0.82;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.24, ribbonY)
        ..lineTo(w * 0.76, ribbonY + 10)
        ..lineTo(w * 0.76, ribbonY + 28)
        ..lineTo(w * 0.24, ribbonY + 18)
        ..close(),
      Paint()..color = gold.withValues(alpha: 0.95),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.24, ribbonY - 2)
        ..lineTo(w * 0.38, ribbonY + 22)
        ..lineTo(w * 0.31, ribbonY + 30)
        ..close(),
      Paint()..color = red.withValues(alpha: 0.9),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.76, ribbonY + 8)
        ..lineTo(w * 0.62, ribbonY + 32)
        ..lineTo(w * 0.69, ribbonY + 40)
        ..close(),
      Paint()..color = red.withValues(alpha: 0.9),
    );

    final shine = Paint()
      ..shader = LinearGradient(
        colors: [Colors.transparent, Colors.white.withValues(alpha: 0.18 + 0.08 * math.sin(t * math.pi * 2)), Colors.transparent],
        stops: [0.2, 0.5, 0.8],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, shine);
  }

  @override
  bool shouldRepaint(_CanadianEmblemPainter oldDelegate) => oldDelegate.reveal != reveal || oldDelegate.t != t;
}

Path _mapleLeafPath(Offset center, double size) {
  const points = [
    [0.0, -1.0],
    [0.13, -0.48],
    [0.42, -0.62],
    [0.30, -0.18],
    [0.74, -0.24],
    [0.43, 0.07],
    [0.56, 0.16],
    [0.13, 0.24],
    [0.09, 0.62],
    [0.0, 0.50],
    [-0.09, 0.62],
    [-0.13, 0.24],
    [-0.56, 0.16],
    [-0.43, 0.07],
    [-0.74, -0.24],
    [-0.30, -0.18],
    [-0.42, -0.62],
    [-0.13, -0.48],
  ];
  final path = Path();
  for (var i = 0; i < points.length; i++) {
    final p = points[i];
    final offset = Offset(center.dx + p[0] * size * 0.5, center.dy + p[1] * size * 0.5);
    if (i == 0) {
      path.moveTo(offset.dx, offset.dy);
    } else {
      path.lineTo(offset.dx, offset.dy);
    }
  }
  path.close();
  return path;
}
