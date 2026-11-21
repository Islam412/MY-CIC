import 'package:flutter/material.dart';

class AppMotion {
  static const Duration fast = Duration(milliseconds: 220);
  static const Duration normal = Duration(milliseconds: 460);
  static const Duration slow = Duration(milliseconds: 720);
  static const Curve curve = Curves.easeOutCubic;
}

class AnimatedEnter extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration duration;
  final double offsetY;
  final double fromScale;

  const AnimatedEnter({
    super.key,
    required this.child,
    this.index = 0,
    this.duration = AppMotion.normal,
    this.offsetY = 18,
    this.fromScale = 0.97,
  });

  @override
  Widget build(BuildContext context) {
    final delayMs = index * 55;
    final totalMs = duration.inMilliseconds + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Curves.linear,
      builder: (context, raw, child) {
        final local = ((raw * totalMs - delayMs) / duration.inMilliseconds).clamp(0.0, 1.0);
        final t = AppMotion.curve.transform(local);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * offsetY),
            child: Transform.scale(scale: fromScale + (1 - fromScale) * t, child: child),
          ),
        );
      },
      child: child,
    );
  }
}

class AppPageTransitionBuilder extends PageTransitionsBuilder {
  const AppPageTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(parent: animation, curve: AppMotion.curve, reverseCurve: Curves.easeInCubic);
    final rtl = Directionality.maybeOf(context) == TextDirection.rtl;
    final begin = rtl ? const Offset(-0.045, 0) : const Offset(0.045, 0);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: begin, end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  }
}
