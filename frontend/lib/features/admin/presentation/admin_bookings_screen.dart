import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/admin/data/admin_repository.dart';
import 'package:serviflow/features/admin/presentation/admin_providers.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class AdminBookingsScreen extends ConsumerWidget {
  const AdminBookingsScreen({super.key});

  Future<void> _updateStatus(
    BuildContext context,
    WidgetRef ref,
    String bookingId,
    String newStatus,
  ) async {
    try {
      await ref
          .read(adminRepositoryProvider)
          .updateBookingStatus(bookingId: bookingId, status: newStatus);
      ref.invalidate(adminFilteredBookingsProvider);
      ref.invalidate(adminAllBookingsProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final filter = ref.watch(adminBookingFilterProvider);
    final bookingsAsync = ref.watch(adminFilteredBookingsProvider);

    final filters = [
      ('all', l10n.allCategory),
      ('pending', l10n.statusPending),
      ('approved', l10n.statusApproved),
      ('completed', l10n.statusCompleted),
      ('rejected', l10n.statusRejected),
      ('cancelled', l10n.statusCancelled),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.manageBookingsTitle)),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final (key, label) = filters[index];
                return ChoiceChip(
                  label: Text(label),
                  selected: filter == key,
                  onSelected: (_) => ref.read(adminBookingFilterProvider.notifier).state = key,
                );
              },
            ),
          ),
          Expanded(
            child: bookingsAsync.when(
              loading: () => const SkeletonListView(),
              error: (err, _) => ErrorStateView(
                message: err.toString(),
                onRetry: () => ref.invalidate(adminFilteredBookingsProvider),
              ),
              data: (bookings) {
                if (bookings.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.event_available_rounded,
                    message: l10n.emptyBookings,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(adminFilteredBookingsProvider);
                    await ref.read(adminFilteredBookingsProvider.future);
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: bookings.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final booking = bookings[index];
                      return AdminBookingCard(
                        booking: booking,
                        onAction: (next) => _updateStatus(context, ref, booking.id, next),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AdminBookingCard extends StatelessWidget {
  final BookingModel booking;
  final ValueChanged<String> onAction;

  const AdminBookingCard({
    super.key,
    required this.booking,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final nextStatuses = allowedNextStatuses(booking.status);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.service?.title ?? 'Service #${booking.serviceId}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                StatusBadge(status: booking.status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${Formatters.displayDate(booking.bookingDate)} · ${booking.timeSlot}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (booking.customer != null) ...[
              const SizedBox(height: 6),
              Text(
                '${booking.customer!.name} · ${booking.customer!.phone}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                booking.customer!.email,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 6),
            Text(
              booking.address,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (booking.notes.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Note: ${booking.notes}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
              ),
            ],
            if (nextStatuses.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: nextStatuses.map((next) {
                  final isReject = next == 'rejected';
                  final label = switch (next) {
                    'approved' => l10n.approveAction,
                    'rejected' => l10n.rejectAction,
                    'completed' => l10n.completeAction,
                    _ => next,
                  };
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: isReject
                        ? OutlinedButton(
                            onPressed: () => onAction(next),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.statusCancelled,
                              side: const BorderSide(color: AppColors.statusCancelled),
                            ),
                            child: Text(label),
                          )
                        : FilledButton(
                            onPressed: () => onAction(next),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(110, 40),
                              backgroundColor: AppColors.forStatus(next),
                            ),
                            child: Text(label),
                          ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
