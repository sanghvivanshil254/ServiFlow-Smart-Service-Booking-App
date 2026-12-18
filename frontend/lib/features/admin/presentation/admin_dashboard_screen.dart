import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviflow/core/storage/local_cache_service.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/jobcard/app_tour_overlay.dart';
import 'package:serviflow/core/widgets/jobcard/flip_counter.dart';
import 'package:serviflow/core/widgets/jobcard/ink_stamp.dart';
import 'package:serviflow/core/widgets/jobcard/paper_skeleton.dart';
import 'package:serviflow/core/widgets/jobcard/ticket_card.dart';
import 'package:serviflow/core/widgets/jobcard/tour_provider.dart';
import 'package:serviflow/core/widgets/jobcard/work_lamp_background.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/admin/presentation/admin_providers.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  final _boardTourKey = GlobalKey();
  OverlayEntry? _tourEntry;
  bool _autoTourScheduled = false;

  @override
  void dispose() {
    _tourEntry?.remove();
    _tourEntry = null;
    super.dispose();
  }

  void _openFilteredBookings(BuildContext context, String statusKey) {
    ref.read(adminBookingFilterProvider.notifier).state = statusKey;
    context.go('/admin/bookings');
  }

  void _startAdminTour() {
    if (!mounted || _tourEntry != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _tourEntry != null) return;
      final l10n = AppLocalizations.of(context)!;
      final navKeys = ref.read(tourNavKeysProvider);
      final steps = <AppTourStep>[
        AppTourStep(
          targetKey: _boardTourKey,
          title: l10n.tourAdminBoardTitle,
          body: l10n.tourAdminBoardBody,
          targetRadius: 18,
        ),
        AppTourStep(
          targetKey: navKeys.adminNavBarKey,
          title: l10n.tourAdminRateTitle,
          body: l10n.tourAdminRateBody,
          subRectFraction: const Rect.fromLTWH(1 / 4, 0, 1 / 4, 1),
          targetRadius: 16,
          targetPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          scrollToTarget: false,
        ),
        AppTourStep(
          targetKey: navKeys.adminNavBarKey,
          title: l10n.tourAdminJobsTitle,
          body: l10n.tourAdminJobsBody,
          subRectFraction: const Rect.fromLTWH(2 / 4, 0, 1 / 4, 1),
          targetRadius: 16,
          targetPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          scrollToTarget: false,
        ),
        AppTourStep(
          targetKey: navKeys.adminNavBarKey,
          title: l10n.tourAdminProfileTitle,
          body: l10n.tourAdminProfileBody,
          subRectFraction: const Rect.fromLTWH(3 / 4, 0, 1 / 4, 1),
          targetRadius: 16,
          targetPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          scrollToTarget: false,
        ),
      ];
      _tourEntry = showJobCardAppTour(
        context,
        steps: steps,
        onFinish: () {
          _tourEntry = null;
          ref.read(localCacheProvider).markTourSeen('admin');
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bookingsAsync = ref.watch(adminAllBookingsProvider);

    ref.listen<int>(adminTourTriggerProvider, (prev, next) {
      if (prev != null && next > prev) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _startAdminTour();
        });
      }
    });

    if (bookingsAsync.hasValue && !_autoTourScheduled) {
      _autoTourScheduled = true;
      if (!ref.read(localCacheProvider).hasSeenTour('admin')) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _startAdminTour();
        });
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboardTitle),
        actions: [
          IconButton(
            onPressed: _startAdminTour,
            tooltip: l10n.appTourReplay,
            icon: Icon(Icons.help_outline_rounded, color: jc.orange),
          ),
        ],
      ),
      body: WorkLampBackground(
        child: bookingsAsync.when(
          loading: () => const PaperSkeleton(count: 4, height: 88),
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
            final pendingPreview = bookings
                .where((b) => b.status.toLowerCase() == 'pending')
                .take(3)
                .toList();

            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(adminAllBookingsProvider);
                await ref.read(adminAllBookingsProvider.future);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  // Dark split-flap dispatch board header
                  Container(
                    key: _boardTourKey,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: jc.dispatchHeaderBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark ? jc.cardBorder : jc.dispatchHeaderBg,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              l10n.dispatchBoardHeader,
                              style: AppTheme.mono(
                                context,
                                fontSize: 11.5,
                                color: jc.dispatchHeaderInk.withValues(alpha: 0.72),
                                letterSpacing: 1.2,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: jc.orange,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: FlipCounter(
                                count: counts['pending'] ?? 0,
                                label: l10n.statusPending,
                                valueColor: AppColors.nightPending,
                                onTap: () => _openFilteredBookings(context, 'pending'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FlipCounter(
                                count: counts['approved'] ?? 0,
                                label: l10n.statusApproved,
                                valueColor: AppColors.nightApproved,
                                onTap: () => _openFilteredBookings(context, 'approved'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FlipCounter(
                                count: counts['completed'] ?? 0,
                                label: l10n.counterDone,
                                valueColor: AppColors.nightCompleted,
                                onTap: () => _openFilteredBookings(context, 'completed'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: FlipCounter(
                                count: counts['rejected'] ?? 0,
                                label: l10n.statusRejected,
                                valueColor: AppColors.nightRejected,
                                compact: true,
                                onTap: () => _openFilteredBookings(context, 'rejected'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FlipCounter(
                                count: counts['cancelled'] ?? 0,
                                label: l10n.statusCancelled,
                                valueColor: jc.dispatchHeaderInk.withValues(alpha: 0.8),
                                compact: true,
                                onTap: () => _openFilteredBookings(context, 'cancelled'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.tapCounterHint,
                          style: AppTheme.mono(
                            context,
                            fontSize: 10,
                            color: jc.dispatchHeaderInk.withValues(alpha: 0.6),
                            letterSpacing: 0.9,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text(
                        l10n.statusPending.toUpperCase(),
                        style: AppTheme.mono(
                          context,
                          fontSize: 11.5,
                          color: jc.muted,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => _openFilteredBookings(context, 'all'),
                        child: Text(l10n.manageBookingsTitle),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (pendingPreview.isEmpty)
                    SizedBox(
                      height: 220,
                      child: EmptyStateView(
                        icon: Icons.event_available_rounded,
                        message: l10n.emptyBookings,
                      ),
                    )
                  else
                    for (final b in pendingPreview)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _DashboardPendingRow(
                          booking: b,
                          onTap: () => _openFilteredBookings(context, 'pending'),
                        ),
                      ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DashboardPendingRow extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback onTap;

  const _DashboardPendingRow({required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final ticketCode = formatTicketNumber(booking.id);

    return Material(
      color: jc.paperObject,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: jc.paperObjectBorder, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#$ticketCode · ${booking.customer?.name ?? l10n.customerFallback}',
                      style: AppTheme.mono(
                        context,
                        fontSize: 11,
                        color: jc.onPaperObjectMuted,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      booking.service?.title ?? l10n.serviceNumberFallback(booking.serviceId),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: jc.onPaperObject,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${Formatters.displayDate(booking.bookingDate, locale)} · ${booking.timeSlot}',
                      style: AppTheme.mono(
                        context,
                        fontSize: 12,
                        color: jc.onPaperObjectMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              InkStamp(
                label: BookingHistoryCard.localizedStatus(booking.status, l10n).toUpperCase(),
                color: jc.paperObjectStatusColor(booking.status),
                fontSize: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
