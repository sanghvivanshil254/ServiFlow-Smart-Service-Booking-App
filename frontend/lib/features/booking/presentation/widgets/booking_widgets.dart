import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/jobcard/hatched_slot_chip.dart';
import 'package:serviflow/core/widgets/jobcard/ink_stamp.dart';
import 'package:serviflow/core/widgets/jobcard/ticket_card.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class SlotGrid extends StatelessWidget {
  final List<SlotStatus> slots;
  final String? selectedSlot;
  final ValueChanged<String> onSelect;

  const SlotGrid({
    super.key,
    required this.slots,
    required this.selectedSlot,
    required this.onSelect,
  });

  static int _slotHour24(String timeSlot) {
    final parts = timeSlot.trim().split(' ');
    if (parts.length != 2) return 12;
    final hm = parts[0].split(':');
    final rawHour = int.tryParse(hm.first) ?? 12;
    final isPm = parts[1].toUpperCase() == 'PM';
    if (isPm && rawHour != 12) return rawHour + 12;
    if (!isPm && rawHour == 12) return 0;
    return rawHour;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final morning = <SlotStatus>[];
    final afternoon = <SlotStatus>[];
    final evening = <SlotStatus>[];

    for (final slot in slots) {
      final h = _slotHour24(slot.timeSlot);
      if (h < 12) {
        morning.add(slot);
      } else if (h < 15) {
        afternoon.add(slot);
      } else {
        evening.add(slot);
      }
    }

    final sections = <(String, List<SlotStatus>)>[
      if (morning.isNotEmpty) (l10n.periodMorning, morning),
      if (afternoon.isNotEmpty) (l10n.periodAfternoon, afternoon),
      if (evening.isNotEmpty) (l10n.periodEvening, evening),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          Text(
            sections[i].$1,
            style: AppTheme.mono(
              context,
              fontSize: 11.5,
              color: jc.muted,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 14,
            children: sections[i].$2.map((slot) {
              final disabled = slot.isDisabled;
              final isSelected = selectedSlot == slot.timeSlot && !disabled;
              return HatchedSlotChip(
                label: slot.timeSlot,
                takenStampLabel: l10n.takenLabel.toUpperCase(),
                taken: slot.taken,
                isPast: slot.isPast,
                selected: isSelected,
                onTap: disabled ? null : () => onSelect(slot.timeSlot),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

class BookingHistoryCard extends StatefulWidget {
  final BookingModel booking;
  final bool isOffline;
  final VoidCallback? onCancel;
  final VoidCallback? onTap;

  const BookingHistoryCard({
    super.key,
    required this.booking,
    this.isOffline = false,
    this.onCancel,
    this.onTap,
  });

  static String localizedStatus(String status, AppLocalizations l10n) =>
      switch (status.toLowerCase()) {
        'pending' => l10n.statusPending,
        'approved' => l10n.statusApproved,
        'completed' => l10n.statusCompleted,
        'rejected' => l10n.statusRejected,
        'cancelled' => l10n.statusCancelled,
        _ => status,
      };

  @override
  State<BookingHistoryCard> createState() => _BookingHistoryCardState();
}

class _BookingHistoryCardState extends State<BookingHistoryCard> {
  bool _animateStamp = false;

  @override
  void didUpdateWidget(covariant BookingHistoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.booking.status.toLowerCase() != widget.booking.status.toLowerCase()) {
      _animateStamp = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final locale = Localizations.localeOf(context).languageCode;
    final booking = widget.booking;
    final statusLower = booking.status.toLowerCase();
    final canCancel = statusLower == 'pending' && widget.onCancel != null;
    final showPendingOnlyNote = statusLower == 'approved';
    final service = booking.service;
    final fallbackIcon = categoryIcon(service?.category ?? '');
    final ticketCode = formatTicketNumber(booking.id);

    return Material(
      color: jc.paperObject,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: jc.paperObjectBorder, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: (service != null && service.imageUrl.isNotEmpty)
                          ? CachedNetworkImage(
                              imageUrl: service.imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(
                                color: jc.orangeTint,
                                child: Icon(fallbackIcon, color: jc.orange, size: 22),
                              ),
                              errorWidget: (_, __, ___) => Container(
                                color: jc.orangeTint,
                                child: Icon(fallbackIcon, color: jc.orange, size: 22),
                              ),
                            )
                          : Container(
                              color: jc.orangeTint,
                              child: Icon(fallbackIcon, color: jc.orange, size: 22),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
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
                          service?.title ?? l10n.serviceNumberFallback(booking.serviceId),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
                    fontSize: 10,
                    angle: -0.05,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.calendar_today_rounded, size: 14, color: jc.orange),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${Formatters.displayDate(booking.bookingDate, locale)} · ${booking.timeSlot}',
                      style: AppTheme.mono(
                        context,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: jc.onPaperObject,
                      ),
                    ),
                  ),
                  if (service != null)
                    Text(
                      Formatters.rupee(service.price),
                      style: AppTheme.mono(
                        context,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: jc.orange,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.location_on_outlined, size: 14, color: jc.onPaperObjectMuted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      booking.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: jc.onPaperObjectMuted,
                          ),
                    ),
                  ),
                ],
              ),
              if (canCancel) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: widget.isOffline ? null : widget.onCancel,
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: Text(l10n.cancelBooking),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: jc.paperObjectStatusColor('cancelled'),
                      side: BorderSide(color: jc.paperObjectStatusColor('cancelled')),
                    ),
                  ),
                ),
              ] else if (showPendingOnlyNote) ...[
                const SizedBox(height: 12),
                DashedHintBox(text: l10n.cancelOnlyPendingHint),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Muted dashed notice used on approved bookings and tracker sheets.
class DashedHintBox extends StatelessWidget {
  final String text;

  const DashedHintBox({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    return CustomPaint(
      painter: _DashedRectPainter(color: jc.hairline),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTheme.mono(
            context,
            fontSize: 11,
            color: jc.onPaperObjectMuted,
          ),
        ),
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;

  _DashedRectPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)));
    for (final metric in path.computeMetrics()) {
      double dist = 0;
      while (dist < metric.length) {
        final end = (dist + 5).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) =>
      oldDelegate.color != color;
}
