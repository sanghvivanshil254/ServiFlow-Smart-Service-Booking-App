import 'package:flutter/material.dart';

/// Subtle entrance fade and vertical slide using TweenAnimationBuilder while respecting reduced motion.
class EntranceFadeSlide extends StatelessWidget {
  final Widget child;
  final int delayMs;
  final double offsetY;
  final Duration duration;

  const EntranceFadeSlide({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.offsetY = 10,
    this.duration = const Duration(milliseconds: 260),
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) return child;

    final totalMs = duration.inMilliseconds + delayMs;
    final startFrac = totalMs <= 0 ? 0.0 : (delayMs / totalMs).clamp(0.0, 0.85);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: totalMs),
      curve: Interval(startFrac, 1.0, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1.0 - value) * offsetY),
            child: child,
          ),
        );
      },
    );
  }
}
