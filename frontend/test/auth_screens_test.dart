import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/features/auth/presentation/login_screen.dart';
import 'package:serviflow/features/auth/presentation/register_screen.dart';
import 'package:serviflow/features/auth/presentation/splash_screen.dart';
import 'package:serviflow/features/auth/presentation/widgets/auth_job_book_shell.dart';
import 'package:serviflow/l10n/app_localizations.dart';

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
}
