import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/widgets/jobcard/flip_counter.dart';
import 'package:serviflow/core/widgets/jobcard/hatched_slot_chip.dart';
import 'package:serviflow/core/widgets/jobcard/house_room_picker.dart';
import 'package:serviflow/core/widgets/jobcard/ink_stamp.dart';
import 'package:serviflow/core/widgets/jobcard/pipeline_tracker.dart';
import 'package:serviflow/core/widgets/jobcard/swipe_dispatch_card.dart';
import 'package:serviflow/core/widgets/jobcard/ticket_card.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/l10n/app_localizations.dart';
import 'package:serviflow/l10n/app_localizations_en.dart';

Widget _wrap(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme ?? AppTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(16), child: child))),
  );
}

BookingModel _booking({
  String id = '6762a1b2c3d4e5f600000421',
  String status = 'pending',
  String date = '2026-12-20',
  String slot = '11:00 AM',
}) {
  final now = DateTime.utc(2026, 12, 18, 9, 2);
  return BookingModel(
    id: id,
    userId: 'u1',
    serviceId: 's1',
    bookingDate: date,
    timeSlot: slot,
    address: 'Flat 14, Sunrise Apts',
    notes: '',
    status: status,
    createdAt: now,
    updatedAt: now,
    service: const BookingServiceSummary(
      id: 's1',
      title: 'Tap, Mixer & Leak Repair',
      category: 'Plumbing',
      price: 299,
      durationMins: 45,
      imageUrl: '',
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('HatchedSlotChip disables taken and past slots', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        Wrap(
          spacing: 12,
          children: [
            HatchedSlotChip(
              label: '09:00 AM',
              takenStampLabel: 'BOOKED',
              taken: false,
              isPast: true,
              selected: false,
              onTap: () => taps++,
            ),
            HatchedSlotChip(
              label: '10:00 AM',
              takenStampLabel: 'BOOKED',
              taken: true,
              isPast: false,
              selected: false,
              onTap: () => taps++,
            ),
            HatchedSlotChip(
              label: '11:00 AM',
              takenStampLabel: 'BOOKED',
              taken: false,
              isPast: false,
              selected: true,
              onTap: () => taps++,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('BOOKED'), findsOneWidget);
    await tester.tap(find.text('09:00 AM'));
    await tester.tap(find.text('10:00 AM'));
    expect(taps, 0);

    await tester.tap(find.text('11:00 AM'));
    expect(taps, 1);
  });

  testWidgets('InkStamp renders uppercase label and animates when animate is true', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const InkStamp(
          label: 'pending',
          color: AppColors.statusPending,
          animate: true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pumpAndSettle();
    expect(find.text('PENDING'), findsOneWidget);
  });

  testWidgets('TicketCard renders #SF-XXXX ticket number, rows, and stamp', (tester) async {
    expect(formatTicketNumber('6762a1b2c3d4e5f600000421'), 'SF-0421');

    await tester.pumpWidget(
      _wrap(
        TicketCard(
          booking: _booking(),
          statusLabel: 'Pending',
          animateStamp: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('JOB CARD'), findsOneWidget);
    expect(find.text('#SF-0421'), findsOneWidget);
    expect(find.text('Tap, Mixer & Leak Repair'), findsOneWidget);
    expect(find.text('Flat 14, Sunrise Apts'), findsOneWidget);
    expect(find.text('PENDING'), findsOneWidget);
  });

  testWidgets('PipelineTracker computes and renders node states for all statuses', (tester) async {
    final l10n = AppLocalizationsEn();
    final futureNow = DateTime.utc(2026, 12, 18, 10, 0);

    final pendingStages = computePipelineStages(_booking(status: 'pending'), l10n, nowUtc: futureNow);
    expect(pendingStages.map((s) => s.state).toList(), [
      PipelineStepState.completed,
      PipelineStepState.current,
      PipelineStepState.future,
      PipelineStepState.future,
    ]);

    final approvedFuture = computePipelineStages(_booking(status: 'approved'), l10n, nowUtc: futureNow);
    expect(approvedFuture.map((s) => s.state).toList(), [
      PipelineStepState.completed,
      PipelineStepState.completed,
      PipelineStepState.current,
      PipelineStepState.future,
    ]);

    final rejectedStages = computePipelineStages(_booking(status: 'rejected'), l10n, nowUtc: futureNow);
    expect(rejectedStages.last.state, PipelineStepState.terminalError);

    await tester.pumpWidget(
      _wrap(
        PipelineTracker(booking: _booking(status: 'approved'), nowUtc: futureNow),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Requested'), findsOneWidget);
    expect(find.text('Dispatcher approved'), findsOneWidget);
    expect(find.text('Pro scheduled'), findsOneWidget);
    expect(find.text('Fixed'), findsOneWidget);
  });

  testWidgets('FlipCounter, SwipeDispatchCard, and HouseRoomPicker render and trigger callbacks',
      (tester) async {
    String? actioned;
    String? roomKey;

    await tester.pumpWidget(
      _wrap(
        Column(
          children: [
            const FlipCounter(count: 4, label: 'Pending'),
            const SizedBox(height: 12),
            SwipeDispatchCard(
              allowedNextStatuses: const ['approved', 'rejected'],
              onAction: (s) => actioned = s,
              approveLabel: 'Approve',
              completeLabel: 'Complete',
              rejectLabel: 'Reject',
              child: const Text('Aarav Patel'),
            ),
            const SizedBox(height: 12),
            HouseRoomPicker(
              rooms: const [
                HouseRoomItem(keyId: 'kitchen', label: 'Kitchen', icon: Icons.kitchen, fixCount: 3),
                HouseRoomItem(keyId: 'bath', label: 'Bathroom', icon: Icons.bathtub, fixCount: 2),
              ],
              onRoomSelected: (r) => roomKey = r.keyId,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('04'), findsOneWidget);
    await tester.tap(find.text('Approve'));
    expect(actioned, 'approved');

    await tester.tap(find.text('Kitchen'));
    expect(roomKey, 'kitchen');
  });

  testWidgets('Night shift theme uses Deep Teal-Slate dark workbench and lifted status colours',
      (tester) async {
    expect(JobCardColors.dark.paper, const Color(0xFF0C1416));
    expect(JobCardColors.dark.card, const Color(0xFF142226));
    expect(JobCardColors.dark.raisedSurface, const Color(0xFF192B30));
    expect(JobCardColors.dark.paperObject, const Color(0xFF142226));
    expect(JobCardColors.dark.onPaperObject, const Color(0xFFF1F7F7));
    expect(JobCardColors.dark.onOrange, const Color(0xFF0C1416));
    expect(JobCardColors.dark.statusColor('pending'), const Color(0xFFF59E0B));
    expect(JobCardColors.dark.paperObjectStatusColor('pending'), const Color(0xFFF59E0B));

    await tester.pumpWidget(
      _wrap(
        Column(
          children: [
            TicketCard(booking: _booking(status: 'pending'), statusLabel: 'Pending'),
            const SizedBox(height: 12),
            const HatchedSlotChip(
              label: '10:00 AM',
              takenStampLabel: 'BOOKED',
              taken: true,
              isPast: false,
              selected: false,
            ),
          ],
        ),
        theme: AppTheme.dark(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('JOB CARD'), findsOneWidget);
    expect(find.text('BOOKED'), findsOneWidget);
  });
}
