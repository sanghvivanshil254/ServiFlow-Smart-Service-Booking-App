import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/jobcard/ink_stamp.dart';
import 'package:serviflow/core/widgets/jobcard/paper_skeleton.dart';
import 'package:serviflow/core/widgets/jobcard/pipeline_tracker.dart';
import 'package:serviflow/core/widgets/jobcard/ticket_card.dart';
import 'package:serviflow/core/widgets/jobcard/work_lamp_background.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/booking/presentation/booking_provider.dart';
import 'package:serviflow/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class BookingHistoryScreen extends ConsumerWidget {
  const BookingHistoryScreen({super.key});

  Future<void> _confirmCancel(
    BuildContext context,
    WidgetRef ref,
    BookingModel booking,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.cancelConfirmTitle),
        content: Text(l10n.cancelConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.keepBooking),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.yesCancel),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(myBookingsProvider.notifier).cancelBooking(booking.id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  void _openTrackerSheet(
    BuildContext context,
    WidgetRef ref,
    BookingModel booking, {
    required bool isOffline,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final locale = Localizations.localeOf(context).languageCode;
    final ticketCode = formatTicketNumber(booking.id);
    final statusLower = booking.status.toLowerCase();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: jc.hairline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.pipelineTitle,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '#$ticketCode · ${booking.service?.title ?? l10n.serviceNumberFallback(booking.serviceId)}',
                          style: AppTheme.mono(
                            context,
                            fontSize: 12,
                            color: jc.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkStamp(
                    label: BookingHistoryCard.localizedStatus(booking.status, l10n).toUpperCase(),
                    color: jc.statusColor(booking.status),
                    fontSize: 11,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${Formatters.displayDate(booking.bookingDate, locale)} · ${booking.timeSlot}',
                style: AppTheme.mono(context, fontSize: 12.5, color: jc.ink),
              ),
              const SizedBox(height: 4),
              Text(
                booking.address,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: jc.muted),
              ),
              const Divider(height: 28),
              PipelineTracker(booking: booking),
              if (statusLower == 'pending') ...[
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: isOffline
                      ? null
                      : () {
                          Navigator.of(sheetCtx).pop();
                          _confirmCancel(context, ref, booking);
                        },
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: Text(l10n.cancelBooking),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: jc.stampRed,
                    side: BorderSide(color: jc.stampRed),
                  ),
                ),
              ] else if (statusLower == 'approved') ...[
                const SizedBox(height: 20),
                DashedHintBox(text: l10n.cancelOnlyPendingHint),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final bookingsAsync = ref.watch(myBookingsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navBookings),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.tabUpcoming),
              Tab(text: l10n.tabCompleted),
              Tab(text: l10n.tabCancelled),
            ],
          ),
        ),
        body: WorkLampBackground(
          child: bookingsAsync.when(
            loading: () => const PaperSkeleton(),
            error: (err, _) => ErrorStateView(
              message: err.toString(),
              onRetry: () => ref.read(myBookingsProvider.notifier).reload(),
            ),
            data: (result) {
              final all = result.data;
              final upcoming = all
                  .where((b) => b.status == 'pending' || b.status == 'approved')
                  .toList();
              final completed = all.where((b) => b.status == 'completed').toList();
              final cancelled = all
                  .where((b) => b.status == 'cancelled' || b.status == 'rejected')
                  .toList();

              return TabBarView(
                children: [
                  _BookingTabList(
                    bookings: upcoming,
                    isOffline: result.fromCache,
                    onRefresh: () => ref.read(myBookingsProvider.notifier).reload(),
                    onTapBooking: (b) => _openTrackerSheet(
                      context,
                      ref,
                      b,
                      isOffline: result.fromCache,
                    ),
                    onCancel: (b) => _confirmCancel(context, ref, b),
                  ),
                  _BookingTabList(
                    bookings: completed,
                    isOffline: result.fromCache,
                    onRefresh: () => ref.read(myBookingsProvider.notifier).reload(),
                    onTapBooking: (b) => _openTrackerSheet(
                      context,
                      ref,
                      b,
                      isOffline: result.fromCache,
                    ),
                  ),
                  _BookingTabList(
                    bookings: cancelled,
                    isOffline: result.fromCache,
                    onRefresh: () => ref.read(myBookingsProvider.notifier).reload(),
                    onTapBooking: (b) => _openTrackerSheet(
                      context,
                      ref,
                      b,
                      isOffline: result.fromCache,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BookingTabList extends StatelessWidget {
  final List<BookingModel> bookings;
  final bool isOffline;
  final Future<void> Function() onRefresh;
  final ValueChanged<BookingModel> onTapBooking;
  final ValueChanged<BookingModel>? onCancel;

  const _BookingTabList({
    required this.bookings,
    required this.isOffline,
    required this.onRefresh,
    required this.onTapBooking,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (bookings.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          children: [
            if (isOffline) const Padding(padding: EdgeInsets.all(16), child: OfflineBanner()),
            SizedBox(
              height: 360,
              child: EmptyStateView(
                icon: Icons.event_note_rounded,
                message: l10n.emptyBookings,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bookings.length + (isOffline ? 1 : 0),
        itemBuilder: (context, index) {
          if (isOffline && index == 0) return const OfflineBanner();
          final booking = bookings[isOffline ? index - 1 : index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BookingHistoryCard(
              key: ValueKey(booking.id),
              booking: booking,
              isOffline: isOffline,
              onTap: () => onTapBooking(booking),
              onCancel: onCancel == null ? null : () => onCancel!(booking),
            ),
          );
        },
      ),
    );
  }
}
