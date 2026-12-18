import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';

/// A slightly rotated safety-orange price sticker with cream kraft backing and mono price.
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
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: jc.paperObject,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: jc.paperObjectBorder, width: 1.2),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: jc.orange,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              priceText,
              style: AppTheme.mono(
                context,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: jc.onOrange,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
