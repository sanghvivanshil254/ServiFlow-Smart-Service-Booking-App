import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serviflow/core/storage/local_cache_service.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/jobcard/tape_measure_date_strip.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/booking/data/booking_repository.dart';
import 'package:serviflow/features/booking/presentation/book_service_screen.dart';
import 'package:serviflow/features/booking/presentation/booking_confirmation_screen.dart';
import 'package:serviflow/features/booking/presentation/booking_provider.dart';
import 'package:serviflow/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:serviflow/features/services/data/service_models.dart';
import 'package:serviflow/features/services/data/services_repository.dart';
import 'package:serviflow/features/services/presentation/services_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class _FakeBookingRepo extends BookingRepository {
  int createCalls = 0;
  bool failWith409 = false;

  _FakeBookingRepo() : super(Dio(), LocalCacheService());

  @override
  Future<BookingModel> createBooking({
    required String serviceId,
    required String bookingDate,
    required String timeSlot,
    required String address,
    String notes = '',
  }) async {
    createCalls++;
    if (failWith409) {
      throw DioException(
        requestOptions: RequestOptions(path: '/api/bookings'),
        response: Response(
          requestOptions: RequestOptions(path: '/api/bookings'),
          statusCode: 409,
          data: {
            'detail': 'That slot was just taken, pick another.',
            'code': 'SLOT_TAKEN',
          },
        ),
        type: DioExceptionType.badResponse,
      );
    }
    return BookingModel(
      id: '69e21000aa00000000000421',
      userId: 'u1',
      serviceId: serviceId,
      bookingDate: bookingDate,
      timeSlot: timeSlot,
      address: address,
      notes: notes,
      status: 'pending',
      createdAt: DateTime.utc(2026, 12, 18),
      updatedAt: DateTime.utc(2026, 12, 18),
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
}

const _sampleService = ServiceModel(
  id: 's1',
  title: 'Tap, Mixer & Leak Repair',
  category: 'Plumbing',
  description: 'Fix dripping taps and mixers cleanly.',
  price: 299,
  durationMins: 45,
  imageUrl: '',
  isActive: true,
);

const _sampleSlots = [
  SlotStatus(timeSlot: '09:00 AM', taken: false, isPast: true),
  SlotStatus(timeSlot: '10:00 AM', taken: true, isPast: false),
  SlotStatus(timeSlot: '11:00 AM', taken: false, isPast: false),
  SlotStatus(timeSlot: '12:00 PM', taken: false, isPast: false),
  SlotStatus(timeSlot: '04:00 PM', taken: false, isPast: false),
];

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('SlotGrid groups Morning/Afternoon/Evening, marks taken BOOKED, disables taken & past',
      (tester) async {
    String? picked;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SlotGrid(
              slots: _sampleSlots,
              selectedSlot: '11:00 AM',
              onSelect: (s) => picked = s,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('MORNING'), findsOneWidget);
    expect(find.text('AFTERNOON'), findsOneWidget);
    expect(find.text('EVENING'), findsOneWidget);
    expect(find.text('BOOKED'), findsOneWidget);

    await tester.tap(find.text('09:00 AM'));
    await tester.tap(find.text('10:00 AM'));
    expect(picked, isNull);

    await tester.tap(find.text('04:00 PM'));
    expect(picked, '04:00 PM');
  });

  testWidgets('TapeMeasureDateStrip formats Gujarati month/day labels cleanly',
      (tester) async {
    final days = [
      DateTime(2026, 12, 18),
      DateTime(2026, 12, 19),
      DateTime(2026, 12, 20),
    ];
    DateTime selected = days.first;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('gu'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => TapeMeasureDateStrip(
              days: days,
              selectedDate: selected,
              onDateSelected: (d) => setState(() => selected = d),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(Formatters.monthYearLabel(days.first, 'gu')), findsOneWidget);
    await tester.tap(find.text(Formatters.monthYearLabel(days.first, 'gu')));
  });

  testWidgets('BookServiceScreen clears slot on date change and handles 409 conflict',
      (tester) async {
    final repo = _FakeBookingRepo()..failWith409 = true;
    final requestedDates = <String>[];

    final router = GoRouter(
      initialLocation: '/book/s1',
      routes: [
        GoRoute(
          path: '/book/s1',
          builder: (_, __) => const BookServiceScreen(
            serviceId: 's1',
            initialService: _sampleService,
          ),
        ),
        GoRoute(
          path: '/booking-confirmed',
          redirect: (_, state) =>
              state.extra is BookingModel ? null : '/bookings',
          builder: (_, state) => BookingConfirmationScreen(
            booking: state.extra as BookingModel?,
          ),
        ),
        GoRoute(
          path: '/bookings',
          builder: (_, __) => const Scaffold(body: Text('Bookings History')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bookingRepositoryProvider.overrideWithValue(repo),
          serviceDetailProvider('s1').overrideWith(
            (ref) async => const CatalogResult(_sampleService),
          ),
          slotsProvider.overrideWith((ref, arg) async {
            requestedDates.add(arg.date);
            return _sampleSlots;
          }),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final istToday = Formatters.istToday();
    expect(requestedDates, contains(Formatters.apiDate(istToday)));

    // Pick a valid slot, then change date -> selected slot clears and new date slots fetch
    await tester.tap(find.text('11:00 AM'));
    await tester.pump();
    expect(find.textContaining('11:00 AM'), findsWidgets);

    final tomorrow = DateTime(istToday.year, istToday.month, istToday.day + 1);
    await tester.tap(find.text(tomorrow.day.toString().padLeft(2, '0')).first);
    await tester.pumpAndSettle();
    expect(requestedDates, contains(Formatters.apiDate(tomorrow)));
    await tester.dragUntilVisible(
      find.byType(ElevatedButton),
      find.byType(ListView).first,
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pick a time slot to lock'), findsOneWidget);

    // Select slot, enter address, force 409 conflict
    await tester.dragUntilVisible(
      find.text('11:00 AM'),
      find.byType(ListView).first,
      const Offset(0, 250),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('11:00 AM'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Service Address'),
      'Flat 14, Sunrise Apartments',
    );
    final cta = find.byType(ElevatedButton);
    await tester.dragUntilVisible(
      cta,
      find.byType(ListView).first,
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    await tester.tap(cta);
    await tester.pumpAndSettle();

    expect(repo.createCalls, 1);
    expect(find.text('That slot was just taken, pick another.'), findsWidgets);
    await tester.dragUntilVisible(
      find.byType(ElevatedButton),
      find.byType(ListView).first,
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pick a time slot to lock'), findsOneWidget);
  });

  testWidgets('/booking-confirmed redirects safely to /bookings when extra is missing',
      (tester) async {
    final router = GoRouter(
      initialLocation: '/booking-confirmed',
      routes: [
        GoRoute(
          path: '/booking-confirmed',
          redirect: (_, state) =>
              state.extra is BookingModel ? null : '/bookings',
          builder: (_, state) => BookingConfirmationScreen(
            booking: state.extra as BookingModel?,
          ),
        ),
        GoRoute(
          path: '/bookings',
          builder: (_, __) => const Scaffold(body: Text('Redirected Bookings')),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Redirected Bookings'), findsOneWidget);
  });
}
