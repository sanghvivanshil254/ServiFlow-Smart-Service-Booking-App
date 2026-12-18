import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serviflow/core/storage/local_cache_service.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/widgets/jobcard/pipeline_tracker.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/booking/data/booking_repository.dart';
import 'package:serviflow/features/booking/presentation/booking_history_screen.dart';
import 'package:serviflow/features/booking/presentation/booking_provider.dart';
import 'package:serviflow/features/services/data/services_repository.dart';
import 'package:serviflow/l10n/app_localizations.dart';

BookingModel _demoBooking(String id, String status, String title, String date) {
  final now = DateTime.utc(2026, 12, 18, 12, 0);
  return BookingModel(
    id: id,
    userId: 'u1',
    serviceId: 's-$id',
    bookingDate: date,
    timeSlot: '11:00 AM',
    address: 'Flat 14, Sunrise Apts, Ahmedabad',
    notes: '',
    status: status,
    createdAt: now,
    updatedAt: now,
    service: BookingServiceSummary(
      id: 's-$id',
      title: title,
      category: 'Plumbing',
      price: 499,
      durationMins: 60,
      imageUrl: '',
    ),
  );
}

class _FakeHistoryRepo extends BookingRepository {
  final List<BookingModel> items;
  final bool fromCache;
  String? cancelledId;

  _FakeHistoryRepo(this.items, {this.fromCache = false})
      : super(Dio(), LocalCacheService());

  @override
  Future<CatalogResult<List<BookingModel>>> fetchMyBookings() async =>
      CatalogResult(items, fromCache: fromCache);

  @override
  Future<BookingModel> cancelBooking(String id) async {
    cancelledId = id;
    final b = items.firstWhere((e) => e.id == id);
    return _demoBooking(b.id, 'cancelled', b.service!.title, b.bookingDate);
  }
}

class _QuietBookingsNotifier extends MyBookingsNotifier {
  final _FakeHistoryRepo repo;

  _QuietBookingsNotifier(this.repo);

  @override
  Future<CatalogResult<List<BookingModel>>> build() => repo.fetchMyBookings();

  @override
  Future<void> reload() async {
    state = AsyncData(await repo.fetchMyBookings());
  }

  @override
  Future<void> cancelBooking(String id) async {
    await repo.cancelBooking(id);
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
      'BookingHistoryScreen shows Upcoming/Completed/Cancelled tabs, opens PipelineTracker sheet for all 5 statuses, and enforces pending-only cancel',
      (tester) async {
    final demoItems = [
      _demoBooking('1001', 'pending', 'Split AC Foam-Jet Servicing', '2026-12-20'),
      _demoBooking('1002', 'approved', 'Tap, Mixer & Leak Repair', '2026-12-21'),
      _demoBooking('1003', 'completed', 'Full Home Deep Cleaning', '2026-12-22'),
      _demoBooking('1004', 'rejected', 'Ceiling Fan & Light Installation', '2026-12-23'),
      _demoBooking('1005', 'cancelled', 'Door Lock & Hinge Alignment', '2026-12-24'),
    ];
    final repo = _FakeHistoryRepo(demoItems);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          myBookingsProvider.overrideWith(() => _QuietBookingsNotifier(repo)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const BookingHistoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Upcoming tab: pending card has Cancel Booking, approved card has dashed hint
    expect(find.text('Split AC Foam-Jet Servicing'), findsOneWidget);
    expect(find.text('Tap, Mixer & Leak Repair'), findsOneWidget);
    expect(find.text('Cancel Booking'), findsOneWidget);
    expect(find.text('Cancel is only possible while pending'), findsOneWidget);

    // 1) Tap pending card -> opens tracker sheet with Cancel button
    await tester.tap(find.text('Split AC Foam-Jet Servicing'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Track the job'), findsOneWidget);
    expect(find.byType(PipelineTracker), findsOneWidget);
    expect(find.text('Dispatcher approved'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    // 2) Tap approved card -> opens tracker sheet with Pro scheduled + dashed note
    await tester.tap(find.text('Tap, Mixer & Leak Repair'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Track the job'), findsOneWidget);
    expect(find.text('Pro scheduled'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    // 3) Switch to Completed tab & open tracker sheet
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Full Home Deep Cleaning'), findsOneWidget);
    expect(find.text('Cancel Booking'), findsNothing);
    await tester.tap(find.text('Full Home Deep Cleaning'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Fixed'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    // 4 & 5) Switch to Cancelled tab & open tracker sheet for rejected + cancelled
    await tester.tap(find.text('Cancelled'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ceiling Fan & Light Installation'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(PipelineTracker), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Door Lock & Hinge Alignment'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(PipelineTracker), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
  });

  test('computePipelineStages uses IST comparison for Scheduled node on approved bookings',
      () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final approved = _demoBooking('2001', 'approved', 'Test Service', '2026-12-20');

    // Dec 20 10:30 AM IST (05:00 UTC) -> 11:00 AM slot is future
    final beforeIst = computePipelineStages(
      approved,
      l10n,
      nowUtc: DateTime.utc(2026, 12, 20, 5, 0),
    );
    expect(beforeIst[2].state, PipelineStepState.current);
    expect(beforeIst[3].state, PipelineStepState.future);

    // Dec 20 11:30 AM IST (06:00 UTC) -> 11:00 AM slot is past
    final afterIst = computePipelineStages(
      approved,
      l10n,
      nowUtc: DateTime.utc(2026, 12, 20, 6, 0),
    );
    expect(afterIst[2].state, PipelineStepState.completed);
    expect(afterIst[3].state, PipelineStepState.current);
  });

  testWidgets('BookingHistoryScreen disables cancel when offline', (tester) async {
    final repo = _FakeHistoryRepo(
      [_demoBooking('1001', 'pending', 'Split AC Foam-Jet Servicing', '2026-12-20')],
      fromCache: true,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          myBookingsProvider.overrideWith(() => _QuietBookingsNotifier(repo)),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const BookingHistoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Offline — showing saved data. Booking actions are disabled.'), findsOneWidget);
    final cancelBtn = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    expect(cancelBtn.onPressed, isNull);
  });
}
