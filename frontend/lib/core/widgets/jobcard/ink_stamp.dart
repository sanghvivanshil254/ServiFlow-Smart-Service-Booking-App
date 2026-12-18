import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:serviflow/core/theme/app_theme.dart';

/// A rotated, dashed-border ink stamp badge that optionally plays a scale "thump" on mount.
class InkStamp extends StatefulWidget {
  final String label;
  final Color color;
  final bool animate;
  final double angle;
  final double fontSize;

  const InkStamp({
    super.key,
    required this.label,
    required this.color,
    this.animate = false,
    this.angle = -0.09,
    this.fontSize = 11,
  });

  @override
  State<InkStamp> createState() => _InkStampState();
}

class _InkStampState extends State<InkStamp> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _scale = Tween<double>(begin: 1.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.bounceOut),
    );
    if (widget.animate) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        if (!reduceMotion) {
          _controller.forward();
          HapticFeedback.mediumImpact();
        } else {
          _controller.value = 1.0;
          HapticFeedback.selectionClick();
        }
      });
    } else {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant InkStamp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && (oldWidget.label != widget.label || !oldWidget.animate)) {
      final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (!reduceMotion) {
        _controller.forward(from: 0);
        HapticFeedback.mediumImpact();
      } else {
        _controller.value = 1.0;
        HapticFeedback.selectionClick();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.label,
      child: ScaleTransition(
        scale: _scale,
        child: Transform.rotate(
          angle: widget.angle,
          child: CustomPaint(
            painter: _DashedStampPainter(color: widget.color),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Text(
                widget.label.toUpperCase(),
                style: AppTheme.mono(
                  context,
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w500,
                  color: widget.color,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedStampPainter extends CustomPainter {
  final Color color;

  _DashedStampPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = color.withValues(alpha: 0.08);
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(4));
    canvas.drawRRect(rrect, bgPaint);

    final borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      const dash = 4.5;
      const gap = 3.0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), borderPaint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedStampPainter oldDelegate) => oldDelegate.color != color;
}
