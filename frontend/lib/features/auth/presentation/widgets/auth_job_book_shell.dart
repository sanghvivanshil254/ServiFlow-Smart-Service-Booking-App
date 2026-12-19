import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/widgets/jobcard/ink_stamp.dart';
import 'package:serviflow/core/widgets/jobcard/work_lamp_background.dart';
import 'package:serviflow/features/profile/presentation/settings_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

/// Shared upper-third job-book entry wrapper and red stamped error strip for Login and Register.
class AuthJobBookScaffold extends ConsumerWidget {
  final String title;
  final String subtitle;
  final String? errorMessage;
  final Widget formBody;
  final Widget footerAction;
  final PreferredSizeWidget? appBar;

  const AuthJobBookScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.formBody,
    required this.footerAction,
    this.errorMessage,
    this.appBar,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jc = context.jobColors;
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPad = appBar == null ? 32.0 : 8.0;

    return Scaffold(
      appBar: appBar,
      body: WorkLampBackground(
        child: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, topPad, 20, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        InkStamp(
                          label: l10n.appTitle,
                          color: jc.orange,
                          fontSize: 12,
                          angle: -0.05,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.jobCardHeader,
                            style: AppTheme.mono(
                              context,
                              fontSize: 11,
                              color: jc.muted,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: isDark ? l10n.themeLight : l10n.themeDark,
                          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                          icon: Icon(
                            isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                            color: jc.ink,
                          ),
                          onPressed: () => ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: jc.muted,
                          ),
                    ),
                    const SizedBox(height: 18),
                    if (errorMessage != null) ...[
                      StampedErrorStrip(message: errorMessage!),
                      const SizedBox(height: 16),
                    ],
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: formBody,
                      ),
                    ),
                    const SizedBox(height: 12),
                    footerAction,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Red dashed stamped banner for inline form/auth errors.
class StampedErrorStrip extends StatelessWidget {
  final String message;

  const StampedErrorStrip({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    return Semantics(
      liveRegion: true,
      label: message,
      child: CustomPaint(
        painter: _StampedStripPainter(color: jc.stampRed),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.error_outline_rounded, color: jc.stampRed, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: jc.stampRed,
                        fontWeight: FontWeight.w600,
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

class _StampedStripPainter extends CustomPainter {
  final Color color;

  _StampedStripPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10));
    canvas.drawRRect(rrect, Paint()..color = color.withValues(alpha: 0.10));

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, (d + 6).clamp(0, metric.length)), stroke);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StampedStripPainter oldDelegate) => oldDelegate.color != color;
}
