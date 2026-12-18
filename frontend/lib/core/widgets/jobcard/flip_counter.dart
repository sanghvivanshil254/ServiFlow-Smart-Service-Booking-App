import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';

/// Dark split-flap counter tile with a horizontal center split line and mono readout.
class FlipCounter extends StatelessWidget {
  final int count;
  final String label;
  final Color? valueColor;
  final VoidCallback? onTap;
  final bool compact;

  const FlipCounter({
    super.key,
    required this.count,
    required this.label,
    this.valueColor,
    this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final formatted = count.clamp(0, 9999).toString().padLeft(2, '0');
    final digitColor = valueColor ?? jc.dispatchHeaderInk;
    final tileBg = isDark ? jc.card : jc.card.withValues(alpha: 0.14);
    final tileBorder = isDark
        ? jc.cardBorder
        : jc.dispatchHeaderInk.withValues(alpha: 0.24);

    return Semantics(
      button: onTap != null,
      label: '$label: $count',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                constraints: BoxConstraints(minHeight: compact ? 54 : 74),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: BoxDecoration(
                  color: tileBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: tileBorder, width: 1.2),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Text(
                          formatted,
                          key: ValueKey(formatted),
                          maxLines: 1,
                          softWrap: false,
                          style: AppTheme.mono(
                            context,
                            fontSize: compact ? 22 : 30,
                            fontWeight: FontWeight.w500,
                            color: digitColor,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Center(
                        child: Container(
                          height: 1.2,
                          color: jc.dispatchHeaderBg.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  softWrap: false,
                  style: AppTheme.mono(
                    context,
                    fontSize: 10.5,
                    color: jc.dispatchHeaderInk.withValues(alpha: 0.78),
                    letterSpacing: 0.9,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
