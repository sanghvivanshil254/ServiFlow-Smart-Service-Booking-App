import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/admin/presentation/admin_providers.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final bookingsAsync = ref.watch(adminAllBookingsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminDashboardTitle)),
      body: bookingsAsync.when(
        loading: () => const SkeletonListView(count: 4, height: 88),
        error: (err, _) => ErrorStateView(
          message: err.toString(),
          onRetry: () => ref.invalidate(adminAllBookingsProvider),
        ),
        data: (bookings) {
          final counts = <String, int>{
            'pending': 0,
            'approved': 0,
            'completed': 0,
            'rejected': 0,
            'cancelled': 0,
          };
          for (final b in bookings) {
            counts[b.status] = (counts[b.status] ?? 0) + 1;
          }

          final items = [
            ('pending', l10n.statusPending, Icons.hourglass_top_rounded),
            ('approved', l10n.statusApproved, Icons.check_circle_outline_rounded),
            ('completed', l10n.statusCompleted, Icons.task_alt_rounded),
            ('rejected', l10n.statusRejected, Icons.cancel_outlined),
            ('cancelled', l10n.statusCancelled, Icons.block_rounded),
          ];

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(adminAllBookingsProvider);
              await ref.read(adminAllBookingsProvider.future);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.45,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final (statusKey, label, icon) = items[index];
                    final color = AppColors.forStatus(statusKey);
                    final count = counts[statusKey] ?? 0;

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          ref.read(adminBookingFilterProvider.notifier).state = statusKey;
                          context.go('/admin/bookings');
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Icon(icon, color: color),
                                  Text(
                                    '$count',
                                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: color,
                                        ),
                                  ),
                                ],
                              ),
                              Text(
                                label,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
