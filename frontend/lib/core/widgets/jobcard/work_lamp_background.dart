import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';

/// Paints a faint warm work-lamp radial glow behind screen content in Night shift.
class WorkLampBackground extends StatelessWidget {
  final Widget child;

  const WorkLampBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!isDark) return child;
    final jc = context.jobColors;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -1.05),
                  radius: 1.05,
                  colors: [
                    jc.blueprintBlue.withValues(alpha: 0.045),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
