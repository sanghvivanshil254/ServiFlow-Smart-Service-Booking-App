import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/widgets/jobcard/ink_stamp.dart';
import 'package:serviflow/core/widgets/jobcard/paper_skeleton.dart';
import 'package:serviflow/core/widgets/jobcard/toolbox_empty_state.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  String _localizedLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (status.toLowerCase()) {
      'pending' => l10n.statusPending,
      'approved' => l10n.statusApproved,
      'completed' => l10n.statusCompleted,
      'rejected' => l10n.statusRejected,
      'cancelled' => l10n.statusCancelled,
      _ => status,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = context.jobColors.statusColor(status);
    return InkStamp(
      label: _localizedLabel(context),
      color: color,
      fontSize: 10.5,
      angle: -0.05,
    );
  }
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: jc.tapeYellow.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: jc.cardBorder, width: 1.2),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, color: jc.ink, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l10n.offlineBanner,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: jc.ink,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return ToolboxEmptyState(
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}

class ErrorStateView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorStateView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline_rounded, size: 44, color: jc.stampRed),
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l10n.retryButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SkeletonListView extends StatelessWidget {
  final int count;
  final double height;

  const SkeletonListView({super.key, this.count = 5, this.height = 104});

  @override
  Widget build(BuildContext context) {
    return PaperSkeleton(count: count, height: height);
  }
}

IconData categoryIcon(String category) {
  final lower = category.toLowerCase();
  if (lower.contains('clean')) return Icons.cleaning_services_rounded;
  if (lower.contains('ac') || lower.contains('appliance')) return Icons.ac_unit_rounded;
  if (lower.contains('plumb')) return Icons.plumbing_rounded;
  if (lower.contains('electric')) return Icons.electrical_services_rounded;
  if (lower.contains('salon')) return Icons.content_cut_rounded;
  if (lower.contains('carpentry')) return Icons.handyman_rounded;
  return Icons.home_repair_service_rounded;
}
