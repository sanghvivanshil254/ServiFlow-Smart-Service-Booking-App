import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/l10n/app_localizations.dart';

/// Playful empty state featuring a custom-painted hardware toolbox illustration.
class ToolboxEmptyState extends StatelessWidget {
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ToolboxEmptyState({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: l10n?.toolboxSemanticsLabel ?? 'Toolbox',
              child: SizedBox(
                width: 96,
                height: 76,
                child: CustomPaint(
                  painter: _ToolboxPainter(
                    bodyColor: jc.orange,
                    lidColor: jc.card,
                    latchColor: jc.tapeYellow,
                    outlineColor: jc.cardBorder,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ToolboxPainter extends CustomPainter {
  final Color bodyColor;
  final Color lidColor;
  final Color latchColor;
  final Color outlineColor;

  _ToolboxPainter({
    required this.bodyColor,
    required this.lidColor,
    required this.latchColor,
    required this.outlineColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeJoin = StrokeJoin.round;

    // Handle arch
    final handlePath = Path()
      ..moveTo(size.width * 0.34, 18)
      ..lineTo(size.width * 0.34, 8)
      ..arcToPoint(
        Offset(size.width * 0.66, 8),
        radius: const Radius.circular(6),
      )
      ..lineTo(size.width * 0.66, 18);
    canvas.drawPath(handlePath, stroke);

    // Lid
    final lidRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(8, 18, size.width - 16, 18),
      const Radius.circular(6),
    );
    canvas.drawRRect(lidRect, Paint()..color = lidColor);
    canvas.drawRRect(lidRect, stroke);

    // Body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(6, 32, size.width - 12, size.height - 38),
      const Radius.circular(8),
    );
    canvas.drawRRect(bodyRect, Paint()..color = bodyColor);
    canvas.drawRRect(bodyRect, stroke);

    // Center latch
    final latchRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(size.width / 2, 34), width: 16, height: 12),
      const Radius.circular(3),
    );
    canvas.drawRRect(latchRect, Paint()..color = latchColor);
    canvas.drawRRect(latchRect, stroke);
  }

  @override
  bool shouldRepaint(covariant _ToolboxPainter oldDelegate) =>
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.lidColor != lidColor ||
      oldDelegate.latchColor != latchColor ||
      oldDelegate.outlineColor != outlineColor;
}
