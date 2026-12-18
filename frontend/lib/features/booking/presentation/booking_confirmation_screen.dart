import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/widgets/jobcard/entrance_fade_slide.dart';
import 'package:serviflow/core/widgets/jobcard/ticket_card.dart';
import 'package:serviflow/core/widgets/jobcard/work_lamp_background.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class BookingConfirmationScreen extends StatefulWidget {
  final BookingModel? booking;
  final List<BookingModel>? bookings;

  const BookingConfirmationScreen({super.key, this.booking, this.bookings});

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  List<BookingModel> get _tickets {
    if (widget.bookings != null && widget.bookings!.isNotEmpty) {
      return widget.bookings!;
    }
    if (widget.booking != null) return [widget.booking!];
    return const [];
  }

  @override
  void initState() {
    super.initState();
    if (_tickets.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/bookings');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tickets = _tickets;
    if (tickets.isEmpty) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;

    return Scaffold(
      body: WorkLampBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.bookingConfirmedTitle,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                if (tickets.length > 1) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.selectedServicesCount(tickets.length).toUpperCase(),
                    style: AppTheme.mono(
                      context,
                      fontSize: 12,
                      color: jc.orange,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                for (var i = 0; i < tickets.length; i++) ...[
                  if (i > 0) const SizedBox(height: 16),
                  EntranceFadeSlide(
                    delayMs: (i.clamp(0, 5)) * 45,
                    child: TicketCard(
                      booking: tickets[i],
                      statusLabel: l10n.statusPending.toUpperCase(),
                      footerNote: l10n.bookingConfirmedSubtitle,
                      animateStamp: true,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => context.go('/bookings'),
                  child: Text(l10n.trackThisJob),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.go('/home'),
                  child: Text(l10n.backHome),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
