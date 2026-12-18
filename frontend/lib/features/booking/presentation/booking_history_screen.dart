import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
        body: bookingsAsync.when(
          loading: () => const SkeletonListView(),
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
                  onCancel: (b) => _confirmCancel(context, ref, b),
                ),
                _BookingTabList(
                  bookings: completed,
                  isOffline: result.fromCache,
                  onRefresh: () => ref.read(myBookingsProvider.notifier).reload(),
                ),
                _BookingTabList(
                  bookings: cancelled,
                  isOffline: result.fromCache,
                  onRefresh: () => ref.read(myBookingsProvider.notifier).reload(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BookingTabList extends StatelessWidget {
  final List<BookingModel> bookings;
  final bool isOffline;
  final Future<void> Function() onRefresh;
  final ValueChanged<BookingModel>? onCancel;

  const _BookingTabList({
    required this.bookings,
    required this.isOffline,
    required this.onRefresh,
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
              booking: booking,
              isOffline: isOffline,
              onCancel: onCancel == null ? null : () => onCancel!(booking),
            ),
          );
        },
      ),
    );
  }
}
