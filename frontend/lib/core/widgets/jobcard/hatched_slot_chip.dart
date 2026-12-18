import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/widgets/jobcard/ink_stamp.dart';

/// A time-slot chip supporting normal, selected (orange), taken (hatched + BOOKED stamp), and past disabled states.
class HatchedSlotChip extends StatelessWidget {
  final String label;
  final String takenStampLabel;
  final bool taken;
  final bool isPast;
  final bool selected;
  final VoidCallback? onTap;

  const HatchedSlotChip({
    super.key,
    required this.label,
    required this.takenStampLabel,
    required this.taken,
    required this.isPast,
    required this.selected,
    this.onTap,
  });

  bool get isDisabled => taken || isPast;

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    final disabled = isDisabled;
    final bgColor = selected && !disabled
        ? jc.orange
        : (disabled ? jc.paper : jc.card);
    final borderColor = selected && !disabled
        ? jc.cardBorder
        : (disabled ? jc.hairline : jc.cardBorder);
    final textColor = selected && !disabled
        ? jc.onOrange
        : (disabled ? jc.muted : jc.ink);

    return Semantics(
      button: true,
      enabled: !disabled,
      selected: selected && !disabled,
      label: taken ? '$label $takenStampLabel' : label,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: disabled ? null : onTap,
              child: CustomPaint(
                painter: taken ? _HatchPainter(color: jc.hatchLine) : null,
                child: IntrinsicWidth(
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 96, minHeight: 48),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      style: AppTheme.mono(
                        context,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                        decoration: taken ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (taken)
            Positioned(
              top: -10,
              right: 4,
              child: InkStamp(
                label: takenStampLabel,
                color: jc.stampRed,
                fontSize: 8.5,
                angle: -0.14,
              ),
            ),
        ],
      ),
    );
  }
}

class _HatchPainter extends CustomPainter {
  final Color color;

  _HatchPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)));
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4;
    const step = 8.0;
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HatchPainter oldDelegate) => oldDelegate.color != color;
}
