import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/features/auth/data/auth_models.dart';
import 'package:serviflow/features/auth/presentation/auth_provider.dart';
import 'package:serviflow/features/profile/presentation/profile_screen.dart';
import 'package:serviflow/features/profile/presentation/settings_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class _FakeProfileAuth extends AuthNotifier {
  int updateCalls = 0;
  String? updatedName;
  String? updatedPhone;

  @override
  Future<AuthUser?> build() async => AuthUser(
        id: 'u-1234',
        name: 'Aarav Patel',
        email: 'user@serviflow.com',
        phone: '9876543211',
        role: 'customer',
        createdAt: DateTime.utc(2026),
      );

  @override
  Future<void> updateProfile({
    required String name,
    required String phone,
    String? password,
  }) async {
    updateCalls++;
    updatedName = name;
    updatedPhone = phone;
    state = AsyncData(
      AuthUser(
        id: 'u-1234',
        name: name.trim(),
        email: 'user@serviflow.com',
        phone: phone.trim(),
        role: 'customer',
        createdAt: DateTime.utc(2026),
      ),
    );
  }
}

class _FakeThemeNotifier extends ThemeModeNotifier {
  @override
  ThemeMode build() => ThemeMode.light;

  @override
  Future<void> setThemeMode(ThemeMode mode) async => state = mode;
}

class _FakeLocaleNotifier extends LocaleNotifier {
  @override
  Locale build() => const Locale('en');

  @override
  Future<void> setLocaleCode(String code) async => state = Locale(code);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('ProfileScreen renders Worker ID card, validates password, saves profile, and localizes Gujarati',
      (tester) async {
    final auth = _FakeProfileAuth();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(() => auth),
          themeModeProvider.overrideWith(_FakeThemeNotifier.new),
          localeProvider.overrideWith(_FakeLocaleNotifier.new),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            final loc = ref.watch(localeProvider);
            final mode = ref.watch(themeModeProvider);
            return MaterialApp(
              locale: loc,
              theme: AppTheme.light(locale: loc),
              darkTheme: AppTheme.dark(locale: loc),
              themeMode: mode,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const ProfileScreen(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('JOB BOOK ID'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('Aarav Patel'), findsWidgets);
    expect(find.text('user@serviflow.com'), findsOneWidget);
    expect(find.text('CUSTOMER'), findsOneWidget);

    // Invalid short password triggers validation without submitting
    await tester.enterText(
      find.widgetWithText(TextFormField, 'New Password (optional)'),
      '123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Use at least 8 characters including a number'), findsOneWidget);
    expect(auth.updateCalls, 0);

    // Clear password and edit name & phone -> saves cleanly
    await tester.enterText(find.widgetWithText(TextFormField, 'New Password (optional)'), '');
    await tester.enterText(find.widgetWithText(TextFormField, 'Full Name'), 'Aarav P');
    await tester.enterText(find.widgetWithText(TextFormField, 'Phone Number (10 digits)'), '9876543299');
    await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
    await tester.pumpAndSettle();
    expect(auth.updateCalls, 1);
    expect(auth.updatedName, 'Aarav P');
    expect(auth.updatedPhone, '9876543299');

    // Switch to Gujarati and verify localized Worker ID & role stamp
    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ગુજરાતી'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 450));
    await tester.pumpAndSettle();

    expect(find.text('ઓળખ કાર્ડ'), findsOneWidget);
    expect(find.text('ગ્રાહક'), findsOneWidget);
  });
}
