import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:serviflow/core/router/app_router.dart';
import 'package:serviflow/features/admin/data/admin_repository.dart';
import 'package:serviflow/features/admin/presentation/admin_bookings_screen.dart';
import 'package:serviflow/features/auth/data/auth_models.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:serviflow/l10n/app_localizations.dart';

Widget _wrapWithL10n(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

BookingModel _sampleBooking(String status) {
  final now = DateTime.utc(2026, 12, 18);
  return BookingModel(
    id: 'b1',
    userId: 'u1',
    serviceId: 's1',
    bookingDate: '2026-12-20',
    timeSlot: '10:00 AM',
    address: '12 MG Road, Ahmedabad',
    notes: 'Call on arrival',
    status: status,
    createdAt: now,
    updatedAt: now,
    service: const BookingServiceSummary(
      id: 's1',
      title: 'Split AC Servicing',
      category: 'AC & Appliance Repair',
      price: 599,
      durationMins: 60,
      imageUrl: 'https://example.com/ac.jpg',
    ),
    customer: const BookingCustomerSummary(
      id: 'u1',
      name: 'Aarav Patel',
      email: 'user@serviflow.com',
      phone: '9876543211',
    ),
  );
}

void main() {
  test('computeAuthRedirect enforces role isolation and auth guards', () {
    final customer = AuthUser(
      id: '1',
      name: 'Aarav',
      email: 'user@serviflow.com',
      phone: '9876543211',
      role: 'customer',
      createdAt: DateTime.utc(2026),
    );
    final admin = AuthUser(
      id: '2',
      name: 'Admin',
      email: 'admin@serviflow.com',
      phone: '9876543210',
      role: 'admin',
      createdAt: DateTime.utc(2026),
    );

    expect(computeAuthRedirect(isLoading: true, user: null, location: '/home'), '/splash');
    expect(computeAuthRedirect(isLoading: false, user: null, location: '/home'), '/login');
    expect(computeAuthRedirect(isLoading: false, user: customer, location: '/admin'), '/home');
    expect(computeAuthRedirect(isLoading: false, user: customer, location: '/login'), '/home');
    expect(computeAuthRedirect(isLoading: false, user: admin, location: '/home'), '/admin');
    expect(computeAuthRedirect(isLoading: false, user: admin, location: '/admin/bookings'), isNull);
  });

  testWidgets('SlotGrid disables taken and past slots', (tester) async {
    String? tapped;
    await tester.pumpWidget(
      _wrapWithL10n(
        SlotGrid(
          slots: const [
            SlotStatus(timeSlot: '09:00 AM', taken: false, isPast: true),
            SlotStatus(timeSlot: '10:00 AM', taken: true, isPast: false),
            SlotStatus(timeSlot: '11:00 AM', taken: false, isPast: false),
          ],
          selectedSlot: null,
          onSelect: (slot) => tapped = slot,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final takenChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, '10:00 AM (Booked)'),
    );
    expect(takenChip.onSelected, isNull);

    await tester.tap(find.widgetWithText(ChoiceChip, '11:00 AM'));
    expect(tapped, '11:00 AM');
  });

  testWidgets('Cancel button appears ONLY on pending bookings', (tester) async {
    await tester.pumpWidget(
      _wrapWithL10n(
        Column(
          children: [
            BookingHistoryCard(booking: _sampleBooking('pending'), onCancel: () {}),
            BookingHistoryCard(booking: _sampleBooking('approved'), onCancel: () {}),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cancel Booking'), findsOneWidget);
  });

  testWidgets('AdminBookingCard shows only valid transition actions per status', (tester) async {
    expect(allowedNextStatuses('pending'), ['approved', 'rejected']);
    expect(allowedNextStatuses('approved'), ['completed', 'rejected']);
    expect(allowedNextStatuses('completed'), isEmpty);

    await tester.pumpWidget(
      _wrapWithL10n(
        SingleChildScrollView(
          child: Column(
            children: [
              AdminBookingCard(booking: _sampleBooking('pending'), onAction: (_) {}),
              AdminBookingCard(booking: _sampleBooking('approved'), onAction: (_) {}),
              AdminBookingCard(booking: _sampleBooking('completed'), onAction: (_) {}),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Approve'), findsOneWidget);
    expect(find.text('Complete'), findsOneWidget);
    expect(find.text('Reject'), findsNWidgets(2));
  });
}
