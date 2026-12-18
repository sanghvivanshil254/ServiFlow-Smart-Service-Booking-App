import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:serviflow/core/widgets/jobcard/entrance_fade_slide.dart';
import 'package:serviflow/core/widgets/jobcard/ticket_card.dart';
import 'package:serviflow/core/widgets/jobcard/work_lamp_background.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class BookingConfirmationScreen extends StatefulWidget {
  final BookingModel? booking;

  const BookingConfirmationScreen({super.key, this.booking});

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.booking == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/bookings');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    if (booking == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    final l10n = AppLocalizations.of(context)!;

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
                const SizedBox(height: 18),
                EntranceFadeSlide(
                  child: TicketCard(
                    booking: booking,
                    statusLabel: l10n.statusPending.toUpperCase(),
                    footerNote: l10n.bookingConfirmedSubtitle,
                    animateStamp: true,
                  ),
                ),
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
