import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/network/dio_client.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/jobcard/ink_stamp.dart';
import 'package:serviflow/core/widgets/jobcard/paper_skeleton.dart';
import 'package:serviflow/core/widgets/jobcard/swipe_dispatch_card.dart';
import 'package:serviflow/core/widgets/jobcard/ticket_card.dart';
import 'package:serviflow/core/widgets/jobcard/work_lamp_background.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/admin/data/admin_repository.dart';
import 'package:serviflow/features/admin/presentation/admin_providers.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/booking/presentation/widgets/booking_widgets.dart';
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
        final msg = unwrapDioError(e).message;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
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
      body: WorkLampBackground(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
                loading: () => const PaperSkeleton(),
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
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                      itemCount: bookings.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final booking = bookings[index];
                        return AdminBookingCard(
                          key: ValueKey(booking.id),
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
      ),
    );
  }
}

class AdminBookingCard extends StatefulWidget {
  final BookingModel booking;
  final FutureOr<void> Function(String) onAction;

  const AdminBookingCard({
    super.key,
    required this.booking,
    required this.onAction,
  });

  @override
  State<AdminBookingCard> createState() => _AdminBookingCardState();
}

class _AdminBookingCardState extends State<AdminBookingCard> {
  bool _animateStamp = false;

  @override
  void didUpdateWidget(covariant AdminBookingCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.booking.status.toLowerCase() != widget.booking.status.toLowerCase()) {
      _animateStamp = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final booking = widget.booking;
    final locale = Localizations.localeOf(context).languageCode;
    final nextStatuses = allowedNextStatuses(booking.status);
    final ticketCode = formatTicketNumber(booking.id);
    final statusLower = booking.status.toLowerCase();

    return SwipeDispatchCard(
      key: ValueKey('${booking.id}_${booking.status}'),
      allowedNextStatuses: nextStatuses,
      onAction: widget.onAction,
      approveLabel: l10n.approveAction,
      completeLabel: l10n.completeAction,
      rejectLabel: l10n.rejectAction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#$ticketCode',
                      style: AppTheme.mono(
                        context,
                        fontSize: 10.5,
                        color: jc.onPaperObjectMuted,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      booking.service?.title ?? l10n.serviceNumberFallback(booking.serviceId),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: jc.onPaperObject,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkStamp(
                label: BookingHistoryCard.localizedStatus(booking.status, l10n).toUpperCase(),
                color: jc.paperObjectStatusColor(booking.status),
                animate: _animateStamp,
                fontSize: 10.5,
                angle: -0.05,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${Formatters.displayDate(booking.bookingDate, locale)} · ${booking.timeSlot}',
            style: AppTheme.mono(
              context,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: jc.onPaperObject,
            ),
          ),
          if (booking.customer != null) ...[
            const SizedBox(height: 8),
            Text(
              '${booking.customer!.name} · ${booking.customer!.phone}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: jc.onPaperObject,
                  ),
            ),
            Text(
              booking.customer!.email,
              style: AppTheme.mono(
                context,
                fontSize: 11.5,
                color: jc.onPaperObjectMuted,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            booking.address,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: jc.onPaperObjectMuted,
                ),
          ),
          if (booking.notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              l10n.notePrefix(booking.notes),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: jc.onPaperObjectMuted,
                  ),
            ),
          ],
          if (nextStatuses.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              statusLower == 'approved' ? l10n.swipeCompleteHint : l10n.swipeHint,
              style: AppTheme.mono(
                context,
                fontSize: 10,
                color: jc.onPaperObjectMuted,
                letterSpacing: 0.7,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
