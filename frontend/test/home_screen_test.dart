import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/features/auth/data/auth_models.dart';
import 'package:serviflow/features/auth/presentation/auth_provider.dart';
import 'package:serviflow/features/services/data/service_models.dart';
import 'package:serviflow/features/services/data/services_repository.dart';
import 'package:serviflow/features/services/presentation/home_screen.dart';
import 'package:serviflow/features/services/presentation/services_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class _FakeAuthNotifier extends AuthNotifier {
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

class _FakeRecentSearchesNotifier extends RecentSearchesNotifier {
  @override
  List<String> build() => const ['AC service'];
}

const _sampleServices = [
  ServiceModel(
    id: 's1',
    title: 'Tap, Mixer & Leak Repair',
    category: 'Plumbing',
    description: 'Fix dripping taps.',
    price: 299,
    durationMins: 45,
    imageUrl: '',
    isActive: true,
  ),
  ServiceModel(
    id: 's2',
    title: 'Split AC Foam-Jet Servicing',
    category: 'AC & Appliance Repair',
    description: 'AC servicing.',
    price: 599,
    durationMins: 60,
    imageUrl: '',
    isActive: true,
  ),
  ServiceModel(
    id: 's3',
    title: 'Classic Haircut & Grooming',
    category: 'Salon at Home',
    description: 'Home haircut.',
    price: 499,
    durationMins: 60,
    imageUrl: '',
    isActive: true,
  ),
];

Widget _wrapHome({bool dark = false}) {
  return ProviderScope(
    overrides: [
      authProvider.overrideWith(_FakeAuthNotifier.new),
      recentSearchesProvider.overrideWith(_FakeRecentSearchesNotifier.new),
      categoriesProvider.overrideWith(
        (ref) async => const CatalogResult(['AC & Appliance Repair', 'Plumbing', 'Salon at Home']),
      ),
      servicesListProvider.overrideWith(
        (ref) async => const CatalogResult(_sampleServices),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomeScreen(),
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('filterServicesForRoom maps rooms to categories client-side', () {
    expect(filterServicesForRoom(_sampleServices, 'bathroom').map((s) => s.id), ['s1']);
    expect(filterServicesForRoom(_sampleServices, 'kitchen').map((s) => s.id), ['s1', 's2']);
    expect(filterServicesForRoom(_sampleServices, 'living').map((s) => s.id), ['s2']);
    expect(filterServicesForRoom(_sampleServices, 'bedroom').map((s) => s.id), ['s3']);
  });

  testWidgets('HomeScreen shows greeting, HouseRoomPicker, immediate clear, and switches to Room View',
      (tester) async {
    await tester.pumpWidget(_wrapHome());
    await tester.pumpAndSettle();

    expect(find.text('Namaste, Aarav'), findsOneWidget);
    expect(find.text('Kitchen'), findsOneWidget);
    expect(find.text('Bathroom'), findsOneWidget);
    expect(find.text('1 FIXES'), findsNWidgets(3)); // bathroom, living, bedroom each have 1

    // Typing immediately displays the clear icon
    expect(find.byIcon(Icons.clear_rounded), findsNothing);
    await tester.enterText(find.byType(TextField), 'tap');
    await tester.pump();
    expect(find.byIcon(Icons.clear_rounded), findsOneWidget);
    await tester.tap(find.byIcon(Icons.clear_rounded));
    await tester.pumpAndSettle();

    // Tapping Bathroom switches to Room View with JobTag and All rooms back chip
    await tester.tap(find.text('Bathroom'));
    await tester.pumpAndSettle();

    expect(find.text('Pick what\'s going wrong'), findsOneWidget);
    expect(find.text('Tap, Mixer & Leak Repair'), findsOneWidget);
    expect(find.text('All rooms'), findsOneWidget);

    await tester.tap(find.text('All rooms'));
    await tester.pumpAndSettle();
    expect(find.text('OR TAP THE ROOM'), findsOneWidget);
  });

  testWidgets('HomeScreen supports multi-selecting services across rooms and categories',
      (tester) async {
    await tester.pumpWidget(_wrapHome());
    await tester.pumpAndSettle();

    // Select Plumbing service inside Bathroom room
    await tester.tap(find.text('Bathroom'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Select Tap, Mixer & Leak Repair'));
    await tester.pumpAndSettle();

    expect(find.text('1 job selected'), findsOneWidget);
    expect(find.text('Book 1'), findsOneWidget);

    // Go back, pick another service from Bedroom room (different category)
    await tester.tap(find.text('All rooms'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bedroom'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Select Classic Haircut & Grooming'));
    await tester.pumpAndSettle();

    expect(find.text('2 jobs selected'), findsOneWidget);
    expect(find.text('Book 2'), findsOneWidget);
    expect(find.textContaining('₹798'), findsOneWidget);

    // Tap the Job Bag bar to open the final review sheet and remove one item
    await tester.tap(find.text('2 jobs selected'));
    await tester.pumpAndSettle();
    expect(find.text('Your Job Bag'), findsOneWidget);
    expect(find.text('Pick date & slot →'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove Tap, Mixer & Leak Repair'));
    await tester.pumpAndSettle();
    expect(find.text('1 job selected'), findsOneWidget);
    expect(find.text('₹499 · 1h · Tap to review & edit'), findsOneWidget);

    // Close sheet and clear remaining bag item
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear bag'));
    await tester.pumpAndSettle();
    expect(find.text('Book 1'), findsNothing);
  });
}
