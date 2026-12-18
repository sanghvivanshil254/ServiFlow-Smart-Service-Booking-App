import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/jobcard/ink_stamp.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/l10n/app_localizations.dart';

/// Builds a job-card ticket code like `SF-0421` from a booking id.
String formatTicketNumber(String bookingId) {
  final cleaned = bookingId.trim();
  if (cleaned.isEmpty) return 'SF-0000';
  final tail = cleaned.length >= 4 ? cleaned.substring(cleaned.length - 4) : cleaned.padLeft(4, '0');
  return 'SF-${tail.toUpperCase()}';
}

/// Tear-off job ticket card with notched sides, dashed perforation, deterministic barcode, and status InkStamp.
class TicketCard extends StatelessWidget {
  final BookingModel booking;
  final String statusLabel;
  final String? footerNote;
  final bool animateStamp;

  const TicketCard({
    super.key,
    required this.booking,
    required this.statusLabel,
    this.footerNote,
    this.animateStamp = false,
  });

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final ticketCode = formatTicketNumber(booking.id);
    final statusColor = jc.paperObjectStatusColor(booking.status);

    return Semantics(
      label: '${l10n.jobCardHeader} $ticketCode',
      child: CustomPaint(
        painter: _TicketBorderPainter(
          fillColor: jc.paperObject,
          borderColor: jc.paperObjectBorder,
          hairlineColor: jc.paperObjectHairline,
          notchYRatio: 0.56,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.jobCardHeader,
                    style: AppTheme.mono(
                      context,
                      fontSize: 12,
                      color: jc.onPaperObjectMuted,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    '#$ticketCode',
                    style: AppTheme.mono(
                      context,
                      fontSize: 13,
                      color: jc.onPaperObject,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                booking.service?.title ?? l10n.serviceNumberFallback(booking.serviceId),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: jc.onPaperObject,
                    ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.whenLabel,
                style: AppTheme.mono(
                  context,
                  fontSize: 11,
                  color: jc.onPaperObjectMuted,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${Formatters.displayDate(booking.bookingDate, locale)} · ${booking.timeSlot}',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: jc.onPaperObject,
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.whereLabel,
                style: AppTheme.mono(
                  context,
                  fontSize: 11,
                  color: jc.onPaperObjectMuted,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                booking.address,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: jc.onPaperObject,
                    ),
              ),
              const SizedBox(height: 36),
              Semantics(
                label: l10n.barcodeSemanticLabel(ticketCode),
                child: SizedBox(
                  height: 44,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _BarcodePainter(seed: booking.id, barColor: jc.onPaperObject),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.showToPro,
                style: AppTheme.mono(
                  context,
                  fontSize: 11,
                  color: jc.onPaperObjectMuted,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      footerNote ?? l10n.dispatcherReviewing,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: jc.onPaperObjectMuted),
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkStamp(
                    label: statusLabel,
                    color: statusColor,
                    animate: animateStamp,
                    fontSize: 13,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketBorderPainter extends CustomPainter {
  final Color fillColor;
  final Color borderColor;
  final Color hairlineColor;
  final double notchYRatio;

  _TicketBorderPainter({
    required this.fillColor,
    required this.borderColor,
    required this.hairlineColor,
    required this.notchYRatio,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const r = 16.0;
    const notchR = 11.0;
    final notchY = (size.height * notchYRatio).clamp(48.0, size.height - 48.0);

    final path = Path()
      ..moveTo(r, 0)
      ..lineTo(size.width - r, 0)
      ..arcToPoint(Offset(size.width, r), radius: const Radius.circular(r))
      ..lineTo(size.width, notchY - notchR)
      ..arcToPoint(
        Offset(size.width, notchY + notchR),
        radius: const Radius.circular(notchR),
        clockwise: false,
      )
      ..lineTo(size.width, size.height - r)
      ..arcToPoint(Offset(size.width - r, size.height), radius: const Radius.circular(r))
      ..lineTo(r, size.height)
      ..arcToPoint(Offset(0, size.height - r), radius: const Radius.circular(r))
      ..lineTo(0, notchY + notchR)
      ..arcToPoint(
        Offset(0, notchY - notchR),
        radius: const Radius.circular(notchR),
        clockwise: false,
      )
      ..lineTo(0, r)
      ..arcToPoint(const Offset(r, 0), radius: const Radius.circular(r))
      ..close();

    canvas.drawPath(path, Paint()..color = fillColor);
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final perfPaint = Paint()
      ..color = hairlineColor
      ..strokeWidth = 1.4;
    double x = notchR + 6;
    while (x < size.width - notchR - 6) {
      canvas.drawLine(Offset(x, notchY), Offset((x + 6).clamp(0.0, size.width - notchR - 6), notchY), perfPaint);
      x += 12;
    }
  }

  @override
  bool shouldRepaint(covariant _TicketBorderPainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.hairlineColor != hairlineColor;
}

class _BarcodePainter extends CustomPainter {
  final String seed;
  final Color barColor;

  _BarcodePainter({required this.seed, required this.barColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = barColor;
    final units = seed.isEmpty ? 'serviflow'.codeUnits : seed.codeUnits;
    double x = 0;
    int idx = 0;
    while (x < size.width) {
      final code = units[idx % units.length] + idx * 7;
      final barWidth = (code % 3 + 1) * 1.6;
      final gap = ((code >> 1) % 3 + 1) * 1.8;
      if (x + barWidth <= size.width) {
        canvas.drawRect(Rect.fromLTWH(x, 0, barWidth, size.height), paint);
      }
      x += barWidth + gap;
      idx++;
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter oldDelegate) =>
      oldDelegate.seed != seed || oldDelegate.barColor != barColor;
}
