import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/widgets/jobcard/ink_stamp.dart';
import 'package:serviflow/core/widgets/jobcard/work_lamp_background.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: WorkLampBackground(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkStamp(
                    label: l10n.appTitle,
                    color: jc.orange,
                    animate: true,
                    fontSize: 22,
                    angle: -0.05,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.jobCardHeader,
                    style: AppTheme.mono(
                      context,
                      fontSize: 12,
                      color: jc.muted,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    label: l10n.appTitle,
                    child: Container(
                      width: 148,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: jc.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: jc.cardBorder, width: 1.5),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          minHeight: 7,
                          backgroundColor: jc.paper,
                          color: jc.orange,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
