import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: slots.map((slot) {
        final isSelected = selectedSlot == slot.timeSlot;
        final disabled = slot.isDisabled;
        return ChoiceChip(
          label: Text(
            slot.taken ? '${slot.timeSlot} (${l10n.takenLabel})' : slot.timeSlot,
            style: TextStyle(
              decoration: slot.taken ? TextDecoration.lineThrough : null,
              color: disabled
                  ? Theme.of(context).disabledColor
                  : (isSelected ? Colors.white : null),
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          selected: isSelected && !disabled,
          selectedColor: AppColors.primary,
          backgroundColor: disabled
              ? Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5)
              : null,
          onSelected: disabled ? null : (_) => onSelect(slot.timeSlot),
        );
      }).toList(),
    );
  }
}

class BookingHistoryCard extends StatelessWidget {
  final BookingModel booking;
  final bool isOffline;
  final VoidCallback? onCancel;

  const BookingHistoryCard({
    super.key,
    required this.booking,
    this.isOffline = false,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canCancel = booking.status == 'pending' && onCancel != null;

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
                const SizedBox(width: 8),
                StatusBadge(status: booking.status),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 15, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  '${Formatters.displayDate(booking.bookingDate)} · ${booking.timeSlot}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.location_on_outlined,
                    size: 15, color: Theme.of(context).colorScheme.outline),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(booking.address, style: Theme.of(context).textTheme.bodySmall),
                ),
              ],
            ),
            if (booking.service != null) ...[
              const SizedBox(height: 8),
              Text(
                Formatters.rupee(booking.service!.price),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
            if (canCancel) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: isOffline ? null : onCancel,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: Text(l10n.cancelBooking),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.statusCancelled,
                    side: const BorderSide(color: AppColors.statusCancelled),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
