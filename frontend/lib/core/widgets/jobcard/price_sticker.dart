import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';

/// A slightly rotated safety-orange price sticker using mono typography.
class PriceSticker extends StatelessWidget {
  final String priceText;
  final double angle;

  const PriceSticker({
    super.key,
    required this.priceText,
    this.angle = -0.05,
  });

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    return Semantics(
      label: priceText,
      child: Transform.rotate(
        angle: angle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: jc.orange,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: jc.cardBorder, width: 1.2),
          ),
          child: Text(
            priceText,
            style: AppTheme.mono(
              context,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.white,
              letterSpacing: 0.4,
            ),
          ),
        ),
      ),
    );
  }
}
