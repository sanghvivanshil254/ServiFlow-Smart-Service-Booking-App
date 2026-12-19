import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:serviflow/core/notifications/notification_service.dart';
import 'package:serviflow/core/router/app_router.dart';
import 'package:serviflow/core/storage/local_cache_service.dart';
import 'package:serviflow/core/storage/secure_storage_service.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/jobcard/entrance_fade_slide.dart';
import 'package:serviflow/core/widgets/jobcard/ink_stamp.dart';
import 'package:serviflow/core/widgets/jobcard/pipeline_tracker.dart';
import 'package:serviflow/core/widgets/jobcard/swipe_dispatch_card.dart';
import 'package:serviflow/core/widgets/jobcard/tape_measure_date_strip.dart';
import 'package:serviflow/core/widgets/jobcard/ticket_card.dart';
import 'package:serviflow/features/admin/data/admin_repository.dart';
import 'package:serviflow/features/admin/presentation/admin_bookings_screen.dart';
import 'package:serviflow/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:serviflow/features/admin/presentation/admin_providers.dart';
import 'package:serviflow/features/admin/presentation/admin_services_screen.dart';
import 'package:serviflow/features/auth/data/auth_models.dart';
import 'package:serviflow/features/auth/data/auth_repository.dart';
import 'package:serviflow/features/auth/presentation/auth_provider.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/booking/data/booking_repository.dart';
import 'package:serviflow/features/booking/presentation/book_service_screen.dart';
import 'package:serviflow/features/booking/presentation/booking_history_screen.dart';
import 'package:serviflow/features/booking/presentation/booking_provider.dart';
import 'package:serviflow/features/profile/presentation/profile_screen.dart';
import 'package:serviflow/features/profile/presentation/settings_provider.dart';
import 'package:serviflow/features/services/data/service_models.dart';
import 'package:serviflow/features/services/data/services_repository.dart';
import 'package:serviflow/features/services/presentation/home_screen.dart';
import 'package:serviflow/features/services/presentation/service_detail_screen.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class _InMemorySecureStorage extends SecureStorageService {
  String? _token;

  @override
  Future<void> saveToken(String token) async => _token = token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> clearToken() async => _token = null;
}

class _InMemoryLocalCache extends LocalCacheService {
  Map<String, String> _seen = {};
  List<Map<String, dynamic>> _bookings = [];
  List<Map<String, dynamic>> _services = [];
  final Map<String, Map<String, dynamic>> _details = {};
  List<String> _cats = [];
  String _localeCode = 'en';

  @override
  Future<void> saveLocaleCode(String code) async => _localeCode = code;

  @override
  String getLocaleCode() => _localeCode;

  @override
  Future<void> saveSeenStatuses(Map<String, String> statuses) async =>
      _seen = Map<String, String>.from(statuses);

  @override
  Map<String, String> getSeenStatuses() => Map<String, String>.from(_seen);

  @override
  Future<void> saveBookings(List<Map<String, dynamic>> bookings) async => _bookings = bookings;

  @override
  List<Map<String, dynamic>> getCachedBookings() => _bookings;

  @override
  Future<void> saveServices(List<Map<String, dynamic>> services) async => _services = services;

  @override
  List<Map<String, dynamic>> getCachedServices() => _services;

  @override
  Future<void> saveServiceDetail(String id, Map<String, dynamic> service) async =>
      _details[id] = service;

  @override
  Map<String, dynamic>? getCachedServiceDetail(String id) => _details[id];

  @override
  Future<void> saveCategories(List<String> categories) async => _cats = categories;

  @override
  List<String> getCachedCategories() => _cats;

  @override
  Future<void> clearUserSessionCaches() async {
    _seen = {};
    _bookings = [];
  }
}

class _SpyNotificationService extends NotificationService {
  final List<String> fired = [];

  @override
  Future<void> init() async {}

  @override
  Future<void> showBookingStatusChanged({
    required int id,
    required String serviceTitle,
    required String newStatus,
  }) async {
    fired.add('$id:$serviceTitle:$newStatus');
  }
}

class _MockAuthRepo extends AuthRepository {
  AuthSession sessionToReturn;
  AuthUser meToReturn;

  _MockAuthRepo(this.sessionToReturn, this.meToReturn) : super(Dio());

  @override
  Future<AuthSession> login({required String email, required String password}) async =>
      sessionToReturn;

  @override
  Future<AuthUser> me() async => meToReturn;

  @override
  Future<void> logout() async {}
}

class _SwitchableBookingRepo extends BookingRepository {
  int fetchCount = 0;
  List<BookingModel> currentBookings = [];

  _SwitchableBookingRepo() : super(Dio(), LocalCacheService());

  @override
  Future<CatalogResult<List<BookingModel>>> fetchMyBookings() async {
    fetchCount++;
    return CatalogResult(currentBookings);
  }

  @override
  Future<List<SlotStatus>> fetchSlots({
    String? serviceId,
    List<String>? serviceIds,
    required String date,
  }) async =>
      const [
        SlotStatus(timeSlot: '09:00 AM', taken: true, isPast: false),
        SlotStatus(timeSlot: '10:00 AM', taken: false, isPast: false),
        SlotStatus(timeSlot: '12:00 PM', taken: false, isPast: false),
        SlotStatus(timeSlot: '03:00 PM', taken: false, isPast: false),
      ];
}

class _MockServicesRepo extends ServicesRepository {
  bool offline = false;
  bool throwOnById = false;
  final List<ServiceModel> items;

  _MockServicesRepo(LocalCacheService cache, this.items) : super(Dio(), cache);

  @override
  Future<CatalogResult<List<ServiceModel>>> fetchServices({
    String? search,
    String? category,
  }) async =>
      CatalogResult(items);

  @override
  Future<CatalogResult<List<String>>> fetchCategories() async =>
      const CatalogResult(['Home Cleaning', 'Plumbing']);

  @override
  Future<CatalogResult<ServiceModel>> fetchServiceById(String id) async {
    if (throwOnById) {
      throw DioException(
        requestOptions: RequestOptions(path: '/api/services/$id'),
        type: DioExceptionType.connectionError,
      );
    }
    return CatalogResult(items.first);
  }
}

class _FakeAdminRepo extends AdminRepository {
  final List<ServiceModel> services;
  final List<BookingModel> bookings;

  _FakeAdminRepo(this.services, this.bookings) : super(Dio());

  @override
  Future<List<ServiceModel>> fetchAllServices() async => services;

  @override
  Future<List<BookingModel>> fetchBookings({String? status}) async => bookings;
}

class _SwitchableAuthNotifier extends AuthNotifier {
  AuthUser _current;
  _SwitchableAuthNotifier(this._current);

  @override
  Future<AuthUser?> build() async => _current;

  void switchUser(AuthUser next) {
    _current = next;
    state = AsyncData(next);
  }
}

class _FixedTheme extends ThemeModeNotifier {
  final ThemeMode mode;
  _FixedTheme(this.mode);

  @override
  ThemeMode build() => mode;
}

class _FixedLocale extends LocaleNotifier {
  final Locale locale;
  _FixedLocale(this.locale);

  @override
  Locale build() => locale;
}

AuthUser _user(String id, String name, String phone, {String role = 'customer'}) => AuthUser(
      id: id,
      name: name,
      email: '$id@serviflow.com',
      phone: phone,
      role: role,
      createdAt: DateTime.utc(2026),
    );

ServiceModel _service(String id, String title) => ServiceModel(
      id: id,
      title: title,
      category: 'Home Cleaning',
      description: 'Deep home cleaning using eco-friendly solutions.',
      price: 1499,
      durationMins: 180,
      imageUrl: '',
      isActive: true,
    );

BookingModel _booking(String id, String status, ServiceModel s) => BookingModel(
      id: id,
      userId: 'u1',
      serviceId: s.id,
      bookingDate: Formatters.apiDate(Formatters.istToday().add(const Duration(days: 2))),
      timeSlot: '11:00 AM',
      address: 'Flat 14, Sunrise Apartments, Ahmedabad',
      notes: 'Call on arrival',
      status: status,
      createdAt: DateTime.utc(2026, 12, 18),
      updatedAt: DateTime.utc(2026, 12, 18),
      service: BookingServiceSummary(
        id: s.id,
        title: s.title,
        category: s.category,
        price: s.price,
        durationMins: s.durationMins,
        imageUrl: s.imageUrl,
      ),
      customer: const BookingCustomerSummary(
        id: 'u1',
        name: 'Aarav Patel',
        email: 'user@serviflow.com',
        phone: '9876543211',
      ),
    );

void main() {
  late Directory hiveDir;

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    hiveDir = await Directory.systemTemp.createTemp('serviflow_stage8_test_');
    Hive.init(hiveDir.path);
    await Hive.openBox<String>(LocalCacheService.boxName);
  });

  tearDownAll(() async {
    await Hive.close();
    if (await hiveDir.exists()) {
      await hiveDir.delete(recursive: true);
    }
  });

  setUp(() async {
    await Hive.box<String>(LocalCacheService.boxName).clear();
  });

  test('Logout and 401 forced logout clear booking/seen caches so switching users never fires cross-user notifications',
      () async {
    final cache = LocalCacheService();
    final storage = _InMemorySecureStorage();
    final notifications = _SpyNotificationService();
    final service = _service('s1', 'Split AC Servicing');

    final userA = _user('uA', 'Aarav', '9876543210');
    final userB = _user('uB', 'Riya', '9876543211');
    final bookingA = _booking('bk_shared_1', 'pending', service);
    final bookingB = _booking('bk_shared_1', 'approved', service);

    final authRepo = _MockAuthRepo(AuthSession(accessToken: 'tokA', user: userA), userA);
    final bookingRepo = _SwitchableBookingRepo()..currentBookings = [bookingA];

    final container = ProviderContainer(
      overrides: [
        localCacheProvider.overrideWithValue(cache),
        secureStorageProvider.overrideWithValue(storage),
        notificationServiceProvider.overrideWithValue(notifications),
        authRepositoryProvider.overrideWithValue(authRepo),
        bookingRepositoryProvider.overrideWithValue(bookingRepo),
      ],
    );
    addTearDown(container.dispose);

    // User A logs in and loads bookings -> seeds seen_booking_statuses
    await container.read(authProvider.notifier).login(email: 'a@x.com', password: 'Password1');
    await container.read(myBookingsProvider.future);
    expect(cache.getSeenStatuses(), {'bk_shared_1': 'pending'});
    expect(notifications.fired, isEmpty);

    // Normal logout clears caches
    await container.read(authProvider.notifier).logout();
    expect(cache.getSeenStatuses(), isEmpty);
    expect(cache.getCachedBookings(), isEmpty);

    // Forced 401 also clears caches
    await cache.saveSeenStatuses({'bk_shared_1': 'pending'});
    await cache.saveBookings([{'id': 'bk_shared_1'}]);
    await container.read(authProvider.notifier).forceLogoutLocally();
    expect(cache.getSeenStatuses(), isEmpty);
    expect(cache.getCachedBookings(), isEmpty);

    // User B logs in -> even with same booking id in 'approved', zero notifications fire
    authRepo.sessionToReturn = AuthSession(accessToken: 'tokB', user: userB);
    authRepo.meToReturn = userB;
    bookingRepo.currentBookings = [bookingB];
    await container.read(authProvider.notifier).login(email: 'b@x.com', password: 'Password1');
    await container.read(myBookingsProvider.future);
    expect(notifications.fired, isEmpty);
    expect(cache.getSeenStatuses(), {'bk_shared_1': 'approved'});
  });

  testWidgets('MyBookingsNotifier pauses polling on paused/detached and refreshes on resume',
      (tester) async {
    final cache = _InMemoryLocalCache();
    final notifications = _SpyNotificationService();
    final bookingRepo = _SwitchableBookingRepo()
      ..currentBookings = [_booking('b1', 'pending', _service('s1', 'AC Repair'))];
    final user = _user('u1', 'Aarav', '9876543210');

    final container = ProviderContainer(
      overrides: [
        localCacheProvider.overrideWithValue(cache),
        notificationServiceProvider.overrideWithValue(notifications),
        bookingRepositoryProvider.overrideWithValue(bookingRepo),
        authProvider.overrideWith(() => _SwitchableAuthNotifier(user)),
      ],
    );
    addTearDown(container.dispose);

    await container.read(authProvider.future);
    await container.read(myBookingsProvider.future);
    final notifier = container.read(myBookingsProvider.notifier);
    expect(bookingRepo.fetchCount, 1);
    expect(notifier.isPollingActive, isTrue);

    // Pause stops polling timer and suppresses silent refreshes
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(notifier.isPollingActive, isFalse);
    await notifier.refreshSilently();
    expect(bookingRepo.fetchCount, 1);

    // Resume triggers immediate fetch and restarts timer
    bookingRepo.currentBookings = [_booking('b1', 'approved', _service('s1', 'AC Repair'))];
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(notifier.isPollingActive, isTrue);
    expect(bookingRepo.fetchCount, 2);
    expect(notifications.fired, hasLength(1));

    // Detached cancels polling timer cleanly
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.detached);
    expect(notifier.isPollingActive, isFalse);
  });

  testWidgets('Reduced motion skips Stamp/Entrance/Pipeline animations and renders state cleanly',
      (tester) async {
    final booking = _booking('b1', 'approved', _service('s1', 'AC Servicing'));
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Column(
              children: [
                const EntranceFadeSlide(child: Text('Entrance Visible')),
                const InkStamp(label: 'APPROVED', color: Colors.green, animate: true),
                PipelineTracker(booking: booking),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Entrance Visible'), findsOneWidget);
    expect(find.text('APPROVED'), findsOneWidget);
    expect(find.text('Dispatcher approved'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProfileScreen re-seeds text controllers when logged-in user id changes',
      (tester) async {
    final auth = _SwitchableAuthNotifier(_user('u1', 'Aarav Patel', '9876543211'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(() => auth),
          themeModeProvider.overrideWith(() => _FixedTheme(ThemeMode.light)),
          localeProvider.overrideWith(() => _FixedLocale(const Locale('en'))),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Aarav Patel'), findsAtLeastNWidgets(1));
    expect(find.text('9876543211'), findsOneWidget);

    auth.switchUser(_user('u2', 'Riya Shah', '9123456780'));
    await tester.pumpAndSettle();
    expect(find.text('Riya Shah'), findsAtLeastNWidgets(1));
    expect(find.text('9123456780'), findsOneWidget);
  });

  test('ServicesRepository caches fetched service details by id for offline fallback', () async {
    final cache = LocalCacheService();
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                '_id': 'svc_detail_only',
                'title': 'Solar Heater Flush',
                'category': 'Plumbing',
                'description': 'Full solar water heater coil flush.',
                'price': 899,
                'duration_mins': 60,
                'image_url': '',
                'is_active': true,
              },
            ),
          );
        },
      ),
    );
    final onlineRepo = ServicesRepository(dio, cache);
    final resOnline = await onlineRepo.fetchServiceById('svc_detail_only');
    expect(resOnline.fromCache, isFalse);
    expect(resOnline.data.title, 'Solar Heater Flush');
    expect(cache.getCachedServices(), isEmpty);

    // Offline Dio should fall back to cached detail by id
    final offlineDio = Dio();
    offlineDio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => handler.reject(
          DioException(requestOptions: options, type: DioExceptionType.connectionError),
        ),
      ),
    );
    final offlineRepo = ServicesRepository(offlineDio, cache);
    final resOffline = await offlineRepo.fetchServiceById('svc_detail_only');
    expect(resOffline.fromCache, isTrue);
    expect(resOffline.data.title, 'Solar Heater Flush');
  });

  testWidgets('TapeMeasureDateStrip and SwipeDispatchCard do not rebuild parents during gestures',
      (tester) async {
    int dateStripParentBuilds = 0;
    int swipeParentBuilds = 0;
    final days = List.generate(14, (i) => DateTime(2026, 12, 18 + i));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Column(
            children: [
              Builder(
                builder: (_) {
                  dateStripParentBuilds++;
                  return TapeMeasureDateStrip(
                    days: days,
                    selectedDate: days.first,
                    onDateSelected: (_) {},
                  );
                },
              ),
              Builder(
                builder: (_) {
                  swipeParentBuilds++;
                  return SwipeDispatchCard(
                    allowedNextStatuses: const ['approved', 'rejected'],
                    onAction: (_) {},
                    approveLabel: 'Approve',
                    completeLabel: 'Complete',
                    rejectLabel: 'Reject',
                    child: const Text('Perf Job Card'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(dateStripParentBuilds, 1);
    expect(swipeParentBuilds, 1);

    await tester.drag(find.byType(ListView).first, const Offset(-140, 0));
    await tester.drag(find.text('Perf Job Card'), const Offset(50, 0));
    await tester.pumpAndSettle();

    expect(dateStripParentBuilds, 1);
    expect(swipeParentBuilds, 1);
  });

  testWidgets('Admin shell bottom nav displays Jobs in EN and કામ in GU', (tester) async {
    final admin = _user('admin1', 'ServiFlow Admin', '9876543210', role: 'admin');
    final s1 = _service('s1', 'Deep Cleaning');
    final b1 = _booking('b1', 'pending', s1);

    for (final lang in ['en', 'gu']) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith(() => _SwitchableAuthNotifier(admin)),
            adminRepositoryProvider.overrideWithValue(_FakeAdminRepo([s1], [b1])),
            themeModeProvider.overrideWith(() => _FixedTheme(ThemeMode.light)),
            localeProvider.overrideWith(() => _FixedLocale(Locale(lang))),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              final router = ref.watch(appRouterProvider);
              return MaterialApp.router(
                routerConfig: router,
                theme: AppTheme.light(locale: Locale(lang)),
                locale: Locale(lang),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(lang == 'en' ? 'Jobs' : 'કામ'),
        findsWidgets,
      );
    }
  });

  testWidgets('All 8 screens render without overflow at 1.3x text scale in EN/GU and Day/Night',
      (tester) async {
    final s1 = _service('s1', 'Split AC Foam-Jet Servicing');
    final bPending = _booking('69e21000aa0000000000f9b8', 'pending', s1);
    final bApproved = _booking('69e21000aa0000000000f9b9', 'approved', s1);
    final customer = _user('u1', 'Aarav Patel', '9876543211');
    final admin = _user('a1', 'Admin', '9876543210', role: 'admin');
    final cache = LocalCacheService();
    final servicesRepo = _MockServicesRepo(cache, [s1]);
    final bookingRepo = _SwitchableBookingRepo()..currentBookings = [bPending, bApproved];
    final adminRepo = _FakeAdminRepo([s1], [bPending, bApproved]);

    final configs = [
      (locale: const Locale('en'), dark: false),
      (locale: const Locale('en'), dark: true),
      (locale: const Locale('gu'), dark: false),
      (locale: const Locale('gu'), dark: true),
    ];

    final screens = <({String name, Widget child, bool asAdmin})>[
      (name: 'Home', child: const HomeScreen(), asAdmin: false),
      (
        name: 'ServiceDetail',
        child: ServiceDetailScreen(serviceId: s1.id, initialService: s1),
        asAdmin: false,
      ),
      (
        name: 'BookService',
        child: BookServiceScreen(serviceId: s1.id, initialService: s1),
        asAdmin: false,
      ),
      (name: 'BookingHistory', child: const BookingHistoryScreen(), asAdmin: false),
      (name: 'Profile', child: const ProfileScreen(), asAdmin: false),
      (name: 'AdminDashboard', child: const AdminDashboardScreen(), asAdmin: true),
      (name: 'AdminServices', child: const AdminServicesScreen(), asAdmin: true),
      (name: 'AdminBookings', child: const AdminBookingsScreen(), asAdmin: true),
    ];

    for (final cfg in configs) {
      for (final scr in screens) {
        final user = scr.asAdmin ? admin : customer;
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey('${scr.name}_${cfg.locale.languageCode}_${cfg.dark}'),
            overrides: [
              localCacheProvider.overrideWithValue(_InMemoryLocalCache()),
              authProvider.overrideWith(() => _SwitchableAuthNotifier(user)),
              servicesRepositoryProvider.overrideWithValue(servicesRepo),
              bookingRepositoryProvider.overrideWithValue(bookingRepo),
              adminRepositoryProvider.overrideWithValue(adminRepo),
              adminAllBookingsProvider.overrideWith((_) async => [bPending, bApproved]),
              adminFilteredBookingsProvider.overrideWith((_) async => [bPending, bApproved]),
              adminServicesProvider.overrideWith((_) async => [s1]),
              themeModeProvider.overrideWith(
                () => _FixedTheme(cfg.dark ? ThemeMode.dark : ThemeMode.light),
              ),
              localeProvider.overrideWith(() => _FixedLocale(cfg.locale)),
            ],
            child: MediaQuery(
              data: const MediaQueryData(
                size: Size(390, 844),
                textScaler: TextScaler.linear(1.3),
              ),
              child: MaterialApp(
                locale: cfg.locale,
                theme: cfg.dark
                    ? AppTheme.dark(locale: cfg.locale)
                    : AppTheme.light(locale: cfg.locale),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: scr.child,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        expect(
          tester.takeException(),
          isNull,
          reason: '${scr.name} threw at 1.3x (${cfg.locale.languageCode}, dark=${cfg.dark})',
        );

        // Also open PipelineTracker sheet on BookingHistory
        if (scr.name == 'BookingHistory') {
          await tester.tap(find.text('Split AC Foam-Jet Servicing').first);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
          expect(
            tester.takeException(),
            isNull,
            reason: 'PipelineTracker sheet threw at 1.3x (${cfg.locale.languageCode}, dark=${cfg.dark})',
          );
        }
      }
    }
  });

  testWidgets('TicketCard localizes booking date in Gujarati', (tester) async {
    final s1 = _service('s1', 'Tap, Mixer & Leak Repair');
    final b1 = _booking('69e21000aa00000000002a7f', 'pending', s1);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('gu'),
        theme: AppTheme.light(locale: const Locale('gu')),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: TicketCard(
            booking: b1,
            statusLabel: 'પેન્ડિંગ',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final expectedDate = Formatters.displayDate(b1.bookingDate, 'gu');
    expect(find.textContaining(expectedDate), findsOneWidget);
  });

  test('NotificationService reads saved locale code and formats EN/GU status strings', () async {
    final cache = _InMemoryLocalCache();
    final svc = NotificationService(cache);

    await cache.saveLocaleCode('en');
    final en = await svc.buildLocalizedContent(
      serviceTitle: 'Split AC Servicing',
      newStatus: 'approved',
    );
    expect(en.title, 'Booking Approved');
    expect(en.body, 'Your booking for Split AC Servicing is now Approved.');

    await cache.saveLocaleCode('gu');
    final gu = await svc.buildLocalizedContent(
      serviceTitle: 'Split AC Servicing',
      newStatus: 'approved',
    );
    expect(gu.title, 'કામની સ્થિતિ: મંજૂર');
    expect(gu.body, 'તમારી Split AC Servicing બુકિંગ હવે મંજૂર છે.');
  });

  test('LocalCacheService recovers from corrupted JSON and AuthNotifier keeps token when offline',
      () async {
    final box = Hive.box<String>(LocalCacheService.boxName);
    await box.put('cached_services', '{bad json');
    await box.put('cached_categories', 'not-a-list');
    await box.put('seen_booking_statuses', '[]');
    final cache = LocalCacheService();
    expect(cache.getCachedServices(), isEmpty);
    expect(cache.getCachedCategories(), isEmpty);
    expect(cache.getSeenStatuses(), isEmpty);

    final storage = _InMemorySecureStorage();
    await storage.saveToken('keep-me-offline');
    await cache.saveBookings([{'id': 'b1'}]);

    final offlineAuthRepo = _OfflineAuthRepo();
    final container = ProviderContainer(
      overrides: [
        localCacheProvider.overrideWithValue(cache),
        secureStorageProvider.overrideWithValue(storage),
        authRepositoryProvider.overrideWithValue(offlineAuthRepo),
      ],
    );
    addTearDown(container.dispose);

    final user = await container.read(authProvider.future);
    expect(user, isNull);
    expect(await storage.readToken(), 'keep-me-offline');
    expect(cache.getCachedBookings(), hasLength(1));
  });
}

class _OfflineAuthRepo extends AuthRepository {
  _OfflineAuthRepo() : super(Dio());

  @override
  Future<AuthUser> me() async {
    throw DioException(
      requestOptions: RequestOptions(path: '/api/auth/me'),
      type: DioExceptionType.connectionError,
    );
  }
}
