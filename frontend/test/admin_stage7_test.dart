import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/widgets/jobcard/flip_counter.dart';
import 'package:serviflow/core/widgets/jobcard/swipe_dispatch_card.dart';
import 'package:serviflow/features/admin/data/admin_repository.dart';
import 'package:serviflow/features/admin/presentation/admin_bookings_screen.dart';
import 'package:serviflow/features/admin/presentation/admin_providers.dart';
import 'package:serviflow/features/admin/presentation/admin_services_screen.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/services/data/service_models.dart';
import 'package:serviflow/l10n/app_localizations.dart';

BookingModel _adminBooking(String id, String status) {
  final now = DateTime.utc(2026, 12, 18, 12, 0);
  return BookingModel(
    id: id,
    userId: 'u1',
    serviceId: 's1',
    bookingDate: '2026-12-20',
    timeSlot: '11:00 AM',
    address: 'Flat 14, Sunrise Apts, Ahmedabad',
    notes: 'Ring bell',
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
    customer: const BookingCustomerSummary(
      id: 'u1',
      name: 'Aarav Patel',
      email: 'user@serviflow.com',
      phone: '9876543211',
    ),
  );
}

const _sampleAdminServices = [
  ServiceModel(
    id: 's1',
    title: 'Tap, Mixer & Leak Repair',
    category: 'Plumbing',
    description: 'Fix dripping taps cleanly.',
    price: 299,
    durationMins: 45,
    imageUrl: 'https://example.com/tap.jpg',
    isActive: true,
  ),
];

class _FakeAdminRepo extends AdminRepository {
  Completer<void>? pendingCompleter;
  bool failPatch = false;
  bool failUpdateService = false;
  final List<(String, String)> patchCalls = [];
  final List<(String, bool)> updateActiveCalls = [];
  final List<String> deleteCalls = [];

  _FakeAdminRepo() : super(Dio());

  @override
  Future<List<BookingModel>> fetchBookings({String? status}) async => [
        _adminBooking('b1', 'pending'),
      ];

  @override
  Future<BookingModel> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    patchCalls.add((bookingId, status));
    if (pendingCompleter != null) {
      await pendingCompleter!.future;
    }
    if (failPatch) {
      throw DioException(
        requestOptions: RequestOptions(path: '/api/admin/bookings/$bookingId/status'),
        response: Response(
          requestOptions: RequestOptions(path: '/api/admin/bookings/$bookingId/status'),
          statusCode: 400,
          data: {'detail': 'Invalid status transition requested', 'code': 'INVALID_TRANSITION'},
        ),
        type: DioExceptionType.badResponse,
      );
    }
    return _adminBooking(bookingId, status);
  }

  @override
  Future<List<ServiceModel>> fetchAllServices() async => _sampleAdminServices;

  @override
  Future<ServiceModel> updateService({
    required String id,
    required String title,
    required String category,
    required String description,
    required double price,
    required int durationMins,
    required String imageUrl,
    required bool isActive,
  }) async {
    updateActiveCalls.add((id, isActive));
    if (failUpdateService) {
      throw DioException(
        requestOptions: RequestOptions(path: '/api/admin/services/$id'),
        response: Response(
          requestOptions: RequestOptions(path: '/api/admin/services/$id'),
          statusCode: 400,
          data: {'detail': 'Could not update rate card item', 'code': 'UPDATE_FAILED'},
        ),
        type: DioExceptionType.badResponse,
      );
    }
    return ServiceModel(
      id: id,
      title: title,
      category: category,
      description: description,
      price: price,
      durationMins: durationMins,
      imageUrl: imageUrl,
      isActive: isActive,
    );
  }

  @override
  Future<ServiceModel> softDeleteService(String id) async {
    deleteCalls.add(id);
    return _sampleAdminServices.first;
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('SwipeDispatchCard enforces allowed directions, threshold, in-flight lock, and button fallbacks',
      (tester) async {
    final actions = <String>[];
    final gate = Completer<void>();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
              SwipeDispatchCard(
                key: const ValueKey('completed'),
                allowedNextStatuses: allowedNextStatuses('completed'),
                onAction: (s) => actions.add('completed:$s'),
                approveLabel: 'Approve',
                completeLabel: 'Complete',
                rejectLabel: 'Reject',
                child: const Text('Completed Job'),
              ),
              SwipeDispatchCard(
                key: const ValueKey('approved'),
                allowedNextStatuses: allowedNextStatuses('approved'),
                onAction: (s) => actions.add('approved:$s'),
                approveLabel: 'Approve',
                completeLabel: 'Complete',
                rejectLabel: 'Reject',
                child: const Text('Approved Job'),
              ),
              SwipeDispatchCard(
                key: const ValueKey('pending'),
                allowedNextStatuses: allowedNextStatuses('pending'),
                onAction: (s) async {
                  actions.add('pending:$s');
                  await gate.future;
                },
                approveLabel: 'Approve',
                completeLabel: 'Complete',
                rejectLabel: 'Reject',
                child: const Text('Pending Job'),
              ),
            ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Terminal card cannot be swiped left or right
    await tester.drag(find.text('Completed Job'), const Offset(130, 0));
    await tester.drag(find.text('Completed Job'), const Offset(-130, 0));
    await tester.pumpAndSettle();
    expect(actions, isEmpty);

    // Sub-threshold swipe springs back without firing
    await tester.drag(find.text('Approved Job'), const Offset(40, 0));
    await tester.pumpAndSettle();
    expect(actions, isEmpty);

    // Right-swipe past threshold on approved triggers COMPLETE (not approve); left triggers REJECT
    await tester.drag(find.text('Approved Job'), const Offset(120, 0));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Approved Job'), const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(actions, ['approved:completed', 'approved:rejected']);

    // In-flight guard: tapping Approve disables Reject, shows spinner, and ignores concurrent swipe
    await tester.ensureVisible(find.text('Approve'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Reject').last);
    await tester.drag(find.text('Pending Job'), const Offset(120, 0));
    await tester.pump();
    expect(actions.where((a) => a.startsWith('pending:')).length, 1);
    gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('AdminBookingsScreen shows error SnackBar and springs card back on failed PATCH',
      (tester) async {
    final repo = _FakeAdminRepo()..failPatch = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [adminRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AdminBookingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.text('Tap, Mixer & Leak Repair'), const Offset(130, 0));
    await tester.pumpAndSettle();

    expect(repo.patchCalls, [('b1', 'approved')]);
    expect(find.text('Invalid status transition requested'), findsOneWidget);
    // Approve button remains enabled (not stuck in flight)
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Approve')).onPressed, isNotNull);
  });

  testWidgets('FlipCounter handles 0, 9, 10, 99, 150 cleanly in English, Gujarati, and 1.3x scale',
      (tester) async {
    const counts = [0, 9, 10, 99, 150];
    for (final locale in [const Locale('en'), const Locale('gu')]) {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          theme: AppTheme.light(locale: locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
            child: Scaffold(
              body: Container(
                color: AppColors.ink,
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: FlipCounter(count: counts[0], label: 'Pending')),
                        const SizedBox(width: 8),
                        Expanded(child: FlipCounter(count: counts[1], label: 'Approved')),
                        const SizedBox(width: 8),
                        Expanded(child: FlipCounter(count: counts[4], label: 'Completed')),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: FlipCounter(count: counts[2], label: 'Rejected', compact: true)),
                        const SizedBox(width: 8),
                        Expanded(child: FlipCounter(count: counts[3], label: 'Cancelled', compact: true)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('00'), findsOneWidget);
      expect(find.text('09'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('99'), findsOneWidget);
      expect(find.text('150'), findsOneWidget);
    }
  });

  testWidgets('AdminServicesScreen optimistically toggles shelf with rollback, clears FAB padding, and validates Add sheet',
      (tester) async {
    final repo = _FakeAdminRepo()..failUpdateService = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminRepositoryProvider.overrideWithValue(repo),
          adminServicesProvider.overrideWith((ref) => repo.fetchAllServices()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AdminServicesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Bottom padding avoids FAB overlap
    final listView = tester.widget<ListView>(find.byType(ListView));
    expect((listView.padding! as EdgeInsets).bottom, greaterThanOrEqualTo(96));

    // Toggle switch -> rolls back cleanly on failure and displays error SnackBar
    expect(find.text('ON SHELF'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(repo.updateActiveCalls, [('s1', false)]);
    expect(find.text('Could not update rate card item'), findsOneWidget);
    expect(find.text('ON SHELF'), findsOneWidget);

    // Open + New service bottom sheet and check field validation
    await tester.tap(find.text('New service'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Title is required'), findsOneWidget);
    expect(find.text('Category is required'), findsOneWidget);
    expect(find.text('Price (INR) must be greater than 0'), findsOneWidget);
    expect(find.text('Description must be at least 5 characters'), findsOneWidget);
  });
}
