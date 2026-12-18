import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config.dart';
import '../../core/locale_controller.dart';
import '../../core/translations.dart';
import '../../state/app_controller.dart';

/// Branded CIC splash screen: the white badge with the red maple leaf and
/// black CIC letters rises with an elastic entrance, orbit rings and a soft
/// red glow breathe behind it, then the title, college line and progress bar
/// settle in before routing to the dashboard or login screen.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  static const Duration displayDuration = Duration(milliseconds: 3200);

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> with TickerProviderStateMixin {
  Timer? _navigateTimer;
  late final AnimationController _entry = AnimationController(vsync: this, duration: const Duration(milliseconds: 1750))..forward();
  late final AnimationController _breath = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat(reverse: true);
  late final AnimationController _orbit = AnimationController(vsync: this, duration: const Duration(milliseconds: 5600))..repeat();
  late final AnimationController _progress = AnimationController(vsync: this, duration: const Duration(milliseconds: 3050))..forward();

  late final Animation<double> _logoFade = CurvedAnimation(parent: _entry, curve: const Interval(0.0, 0.32, curve: Curves.easeOut));
  late final Animation<double> _logoScale = Tween<double>(begin: 0.52, end: 1.0)
      .animate(CurvedAnimation(parent: _entry, curve: const Interval(0.0, 0.78, curve: Curves.elasticOut)));
  late final Animation<double> _logoRotate = Tween<double>(begin: -0.16, end: 0.0)
      .animate(CurvedAnimation(parent: _entry, curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic)));
  late final Animation<double> _ringFade = CurvedAnimation(parent: _entry, curve: const Interval(0.12, 0.55, curve: Curves.easeOut));
  late final Animation<double> _titleFade = CurvedAnimation(parent: _entry, curve: const Interval(0.4, 0.78, curve: Curves.easeOut));
  late final Animation<Offset> _titleSlide = Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero)
      .animate(CurvedAnimation(parent: _entry, curve: const Interval(0.4, 0.85, curve: Curves.easeOutCubic)));
  late final Animation<double> _detailFade = CurvedAnimation(parent: _entry, curve: const Interval(0.62, 1.0, curve: Curves.easeOut));
  late final Animation<Offset> _detailSlide = Tween<Offset>(begin: const Offset(0, 0.22), end: Offset.zero)
      .animate(CurvedAnimation(parent: _entry, curve: const Interval(0.62, 1.0, curve: Curves.easeOutCubic)));

  @override
  void initState() {
    super.initState();
    _navigateTimer = Timer(SplashPage.displayDuration, () {
      if (!mounted) return;
      // A notification tap may already have navigated away from the splash.
      try {
        if (GoRouterState.of(context).matchedLocation != '/splash') return;
      } catch (_) {}
      final loggedIn = ref.read(appProvider).currentUser != null;
      context.go(loggedIn ? '/dashboard' : '/login');
    });
  }

  @override
  void dispose() {
    _navigateTimer?.cancel();
    _entry.dispose();
    _breath.dispose();
    _orbit.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arabic = appLocale.value.languageCode == 'ar';
    final slogan = arabic ? 'معهدك، معك دائماً' : 'Your institute, always with you';
    final subtitle = arabic ? 'المعهد الكندي — مصر' : 'Canadian Institute — Egypt';

    return Directionality(
      textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF06090F),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 680 || constraints.maxWidth < 360;
            final badge = (constraints.maxWidth * 0.44).clamp(126.0, 196.0);
            return Stack(
              fit: StackFit.expand,
              children: [
                AnimatedBuilder(
                  animation: Listenable.merge([_breath, _orbit]),
                  builder: (context, _) => CustomPaint(
                    painter: _SplashBackdropPainter(breath: _breath.value, orbit: _orbit.value, compact: compact),
                  ),
                ),
                SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: compact ? 14 : 24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: badge + 76,
                              height: badge + 76,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  FadeTransition(
                                    opacity: _ringFade,
                                    child: AnimatedBuilder(
                                      animation: Listenable.merge([_orbit, _breath]),
                                      builder: (context, _) => CustomPaint(
                                        size: Size.square(badge + 76),
                                        painter: _OrbitRingsPainter(orbit: _orbit.value, breath: _breath.value),
                                      ),
                                    ),
                                  ),
                                  FadeTransition(
                                    opacity: _logoFade,
                                    child: ScaleTransition(
                                      scale: _logoScale,
                                      child: RotationTransition(
                                        turns: _logoRotate,
                                        child: Container(
                                          width: badge,
                                          height: badge,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFFD41C24).withValues(alpha: 0.26 + 0.12 * _breath.value),
                                                blurRadius: 38 + 14 * _breath.value,
                                                spreadRadius: 2,
                                              ),
                                              BoxShadow(
                                                color: Colors.black.withValues(alpha: 0.45),
                                                blurRadius: 26,
                                                offset: const Offset(0, 14),
                                              ),
                                            ],
                                          ),
                                          child: Image.asset(
                                            'assets/images/cic_emblem.png',
                                            key: const Key('splash-logo'),
                                            fit: BoxFit.contain,
                                            filterQuality: FilterQuality.high,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: compact ? 10 : 18),
                            FadeTransition(
                              opacity: _titleFade,
                              child: SlideTransition(
                                position: _titleSlide,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: AppText(
                                    AppConfig.appName,
                                    key: const Key('splash-title'),
                                    style: TextStyle(
                                      fontSize: compact ? 35 : 44,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: 0.4,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            FadeTransition(
                              opacity: _detailFade,
                              child: AnimatedBuilder(
                                animation: _entry,
                                builder: (context, _) => Container(
                                  height: 3,
                                  width: 56 + 22 * Curves.easeOut.transform(_entry.value.clamp(0.0, 1.0)),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(3),
                                    gradient: const LinearGradient(colors: [Color(0xFFE8C15A), Color(0xFFD41C24)]),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: compact ? 12 : 16),
                            FadeTransition(
                              opacity: _detailFade,
                              child: SlideTransition(
                                position: _detailSlide,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: AppText(
                                    subtitle,
                                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFFE8C15A), letterSpacing: 2.2),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: compact ? 8 : 12),
                            FadeTransition(
                              opacity: _detailFade,
                              child: Column(
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: AppText(
                                      'CANADIAN INTERNATIONAL COLLEGE',
                                      style: TextStyle(fontSize: compact ? 8.5 : 9.5, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.72), letterSpacing: 2.2),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'THE FUTURE IS YOURS',
                                      style: TextStyle(fontFamily: 'Almarai', fontSize: 9.5, fontWeight: FontWeight.w800, color: Color(0xFFE3262E), letterSpacing: 2.8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: compact ? 22 : 32),
                            FadeTransition(
                              opacity: _detailFade,
                              child: SizedBox(
                                width: 178,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: AnimatedBuilder(
                                    animation: _progress,
                                    builder: (context, _) => LinearProgressIndicator(
                                      value: Curves.easeInOutCubic.transform(_progress.value.clamp(0.0, 1.0)),
                                      minHeight: 4,
                                      backgroundColor: Colors.white.withValues(alpha: 0.14),
                                      valueColor: const AlwaysStoppedAnimation(Color(0xFFE8C15A)),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            FadeTransition(
                              opacity: _detailFade,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: AppText(
                                    slogan,
                                    style: TextStyle(fontSize: compact ? 10 : 11, color: Colors.white.withValues(alpha: 0.62), letterSpacing: 0.4),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SplashBackdropPainter extends CustomPainter {
  final double breath;
  final double orbit;
  final bool compact;

  const _SplashBackdropPainter({required this.breath, required this.orbit, required this.compact});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h * (compact ? 0.3 : 0.32));

    // Deep navy base with a warm red sunrise glow behind the badge.
    final base = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF05070B), Color(0xFF0A101B), Color(0xFF0D1524)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, base);

    final redGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFD41C24).withValues(alpha: 0.22 + 0.06 * breath),
          const Color(0xFFD41C24).withValues(alpha: 0.06),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: w * 0.62));
    canvas.drawCircle(center, w * 0.62, redGlow);

    // Soft aurora blobs in the corners.
    final aura = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFF2962A8).withValues(alpha: 0.11 + 0.03 * breath), Colors.transparent],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.06, h * 0.18), radius: w * 0.55));
    canvas.drawCircle(Offset(w * 0.06, h * 0.18), w * 0.55, aura);
    final aura2 = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFFE8C15A).withValues(alpha: 0.065), Colors.transparent],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.94, h * 0.78), radius: w * 0.55));
    canvas.drawCircle(Offset(w * 0.94, h * 0.78), w * 0.55, aura2);

    // Twinkling stars across the backdrop.
    final starPaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < (compact ? 26 : 42); i++) {
      final fx = (math.sin(i * 12.9898 + 1.7) * 43758.5453) % 1.0;
      final fy = (math.sin(i * 78.233 + 4.2) * 12543.1234) % 1.0;
      final x = fx.abs() * w;
      final y = fy.abs() * h;
      final twinkle = 0.5 + 0.5 * math.sin(orbit * math.pi * 2 + i * 1.7);
      final radius = (i % 5 == 0 ? 1.45 : 0.85) * (0.7 + 0.4 * twinkle);
      starPaint.color = Colors.white.withValues(alpha: 0.12 + 0.34 * twinkle * breath.clamp(0.35, 1.0));
      canvas.drawCircle(Offset(x, y), radius, starPaint);
    }

    // Subtle dot grid near the bottom for depth.
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..style = PaintingStyle.fill;
    const spacing = 26.0;
    for (var x = 18.0; x < w; x += spacing) {
      for (var y = h * 0.62; y < h; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.1, gridPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SplashBackdropPainter oldDelegate) =>
      oldDelegate.breath != breath || oldDelegate.orbit != orbit || oldDelegate.compact != compact;
}

class _OrbitRingsPainter extends CustomPainter {
  final double orbit;
  final double breath;

  const _OrbitRingsPainter({required this.orbit, required this.breath});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // Faint base ring with breathing opacity.
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Colors.white.withValues(alpha: 0.09 + 0.04 * breath);
    canvas.drawCircle(center, radius, base);
    canvas.drawCircle(center, radius * 0.84, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.055));

    // Rotating red/gold arcs.
    final redArc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        colors: [Colors.transparent, Color(0xFFE3262E), Color(0xFFE8C15A), Colors.transparent],
        stops: [0.0, 0.35, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(orbit * math.pi * 2);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), 0, math.pi * 0.72, false, redArc);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius * 0.84), math.pi, math.pi * 0.5, false, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFE8C15A).withValues(alpha: 0.45));
    canvas.restore();

    // Four orbiting sparks.
    final spark = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 4; i++) {
      final angle = orbit * math.pi * 2 + i * (math.pi / 2);
      final point = Offset(center.dx + math.cos(angle) * radius, center.dy + math.sin(angle) * radius);
      spark.color = (i.isEven ? const Color(0xFFE8C15A) : const Color(0xFFE3262E)).withValues(alpha: 0.7);
      canvas.drawCircle(point, 2.1 + 0.5 * breath, spark);
      spark.color = Colors.white.withValues(alpha: 0.16);
      canvas.drawCircle(point, 5.5, spark);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbitRingsPainter oldDelegate) => oldDelegate.orbit != orbit || oldDelegate.breath != breath;
}
