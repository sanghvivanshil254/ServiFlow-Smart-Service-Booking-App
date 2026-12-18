import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/widgets/jobcard/app_tour_overlay.dart';
import 'package:serviflow/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:serviflow/features/admin/presentation/admin_providers.dart';
import 'package:serviflow/features/auth/data/auth_models.dart';
import 'package:serviflow/features/auth/presentation/auth_provider.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/services/data/service_models.dart';
import 'package:serviflow/features/services/data/services_repository.dart';
import 'package:serviflow/features/services/presentation/home_screen.dart';
import 'package:serviflow/features/services/presentation/services_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class _FakeCustAuth extends AuthNotifier {
  @override
  Future<AuthUser?> build() async => AuthUser(
        id: 'u1',
        name: 'Aarav Patel',
        email: 'user@serviflow.com',
        phone: '9876543211',
        role: 'customer',
        createdAt: DateTime.utc(2026),
      );
}

class _FakeRecent extends RecentSearchesNotifier {
  @override
  List<String> build() => const ['AC service'];
}

const _tourServices = [
  ServiceModel(
    id: 's1',
    title: 'Tap, Mixer & Leak Repair',
    category: 'Plumbing',
    description: 'Stops drips cleanly.',
    price: 299,
    durationMins: 45,
    imageUrl: '',
    isActive: true,
  ),
];

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('showJobCardAppTour walks steps with Next, Back, Done, and Skip', (tester) async {
    final k1 = GlobalKey();
    final k2 = GlobalKey();
    final kUnmounted = GlobalKey();
    var finished = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (ctx) => Column(
              children: [
                ElevatedButton(
                  key: k1,
                  onPressed: () {
                    showJobCardAppTour(
                      ctx,
                      steps: [
                        AppTourStep(targetKey: k1, title: 'Step One', body: 'First target'),
                        AppTourStep(targetKey: kUnmounted, title: 'Missing', body: 'Skipped'),
                        AppTourStep(targetKey: k2, title: 'Step Two', body: 'Second target'),
                      ],
                      onFinish: () => finished = true,
                    );
                  },
                  child: const Text('Start'),
                ),
                const SizedBox(height: 240),
                Container(key: k2, height: 48, width: 120, color: Colors.orange),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(find.text('STEP 1 OF 2'), findsOneWidget);
    expect(find.text('Step One'), findsOneWidget);

    await tester.tap(find.text('Next →'));
    await tester.pumpAndSettle();

    expect(find.text('STEP 2 OF 2'), findsOneWidget);
    expect(find.text('Step Two'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Step One'), findsOneWidget);

    await tester.tap(find.text('Next →'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Got it!'));
    await tester.pumpAndSettle();

    expect(finished, isTrue);
    expect(find.text('Step Two'), findsNothing);
  });

  testWidgets('HomeScreen launches interactive Customer Tour in EN and GU at 1.3x scale without overflow',
      (tester) async {
    for (final code in ['en', 'gu']) {
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey('tour-$code'),
          overrides: [
            authProvider.overrideWith(_FakeCustAuth.new),
            recentSearchesProvider.overrideWith(_FakeRecent.new),
            categoriesProvider.overrideWith((ref) async => const CatalogResult(['Plumbing'])),
            servicesListProvider.overrideWith((ref) async => const CatalogResult(_tourServices)),
          ],
          child: MaterialApp(
            locale: Locale(code),
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (ctx, child) => MediaQuery(
              data: MediaQuery.of(ctx).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.help_outline_rounded));
      await tester.pumpAndSettle();

      final expectedTitle = code == 'en' ? 'Search by symptom or service' : 'સમસ્યા કે સેવા શોધો';
      expect(find.text(expectedTitle), findsOneWidget);

      // Walk through all 5 mounted steps (NavBar step is absent in standalone HomeScreen pump)
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.text(code == 'en' ? 'Next →' : 'આગળ →'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(code == 'en' ? 'Got it!' : 'સમજાઈ ગયું!'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('AdminDashboardScreen launches Admin Dispatch Board tour via help icon',
      (tester) async {
    final sampleBookings = [
      BookingModel(
        id: '69e21000aa00000000000111',
        userId: 'u1',
        serviceId: 's1',
        bookingDate: '2026-12-20',
        timeSlot: '10:00 AM',
        address: 'Flat 14, Sunrise Apts',
        notes: '',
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
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminAllBookingsProvider.overrideWith((ref) async => sampleBookings),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AdminDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.help_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Live Dispatch Board'), findsOneWidget);
    await tester.tap(find.text('Got it!'));
    await tester.pumpAndSettle();
    expect(find.text('Live Dispatch Board'), findsNothing);
  });
}
