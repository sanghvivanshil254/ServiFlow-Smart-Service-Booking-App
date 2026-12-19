import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/features/auth/data/auth_models.dart';
import 'package:serviflow/features/auth/presentation/auth_provider.dart';
import 'package:serviflow/features/auth/presentation/login_screen.dart';
import 'package:serviflow/features/auth/presentation/register_screen.dart';
import 'package:serviflow/features/auth/presentation/splash_screen.dart';
import 'package:serviflow/features/auth/presentation/widgets/auth_job_book_shell.dart';
import 'package:serviflow/features/profile/presentation/settings_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class _SpyAuthNotifier extends AuthNotifier {
  final List<(String email, String password)> loginCalls = [];

  @override
  Future<AuthUser?> build() async => null;

  @override
  Future<void> login({required String email, required String password}) async {
    loginCalls.add((email, password));
  }
}

Widget _wrapAuth(Widget child, {Locale locale = const Locale('en'), bool dark = false}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.light(locale: locale),
      darkTheme: AppTheme.dark(locale: locale),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('SplashScreen renders stamped ServiFlow mark and pipe loader', (tester) async {
    await tester.pumpWidget(_wrapAuth(const SplashScreen()));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('SERVIFLOW'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('LoginScreen shows job-book copy, validates, and StampedErrorStrip renders',
      (tester) async {
    await tester.pumpWidget(_wrapAuth(const LoginScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Sign in to your job book'), findsOneWidget);
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    expect(find.text('Email is required'), findsOneWidget);

    await tester.pumpWidget(_wrapAuth(const Scaffold(body: StampedErrorStrip(message: 'Invalid credentials'))));
    await tester.pumpAndSettle();
    expect(find.text('Invalid credentials'), findsOneWidget);
  });

  testWidgets('RegisterScreen validates localized Gujarati error messages', (tester) async {
    await tester.pumpWidget(_wrapAuth(const RegisterScreen(), locale: const Locale('gu')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ખાતું બનાવો'));
    await tester.pumpAndSettle();
    expect(find.text('ઇમેઇલ લખવો જરૂરી છે'), findsOneWidget);
  });

  testWidgets('LoginScreen quick demo slider triggers Demo User and Demo Admin login',
      (tester) async {
    final spy = _SpyAuthNotifier();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authProvider.overrideWith(() => spy)],
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Demo User'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Demo Admin'));
    await tester.pumpAndSettle();

    expect(spy.loginCalls, [
      ('user@serviflow.com', 'User@123'),
      ('admin@serviflow.com', 'Admin@123'),
    ]);
  });

  testWidgets('LoginScreen theme toggle switches between light and dark mode', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (_, ref, __) {
            final mode = ref.watch(themeModeProvider);
            return MaterialApp(
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: mode,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const LoginScreen(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.light_mode_rounded));
    await tester.pumpAndSettle();
    expect(container.read(themeModeProvider), ThemeMode.light);
  });
}
