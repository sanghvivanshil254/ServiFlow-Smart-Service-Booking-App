import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:serviflow/core/notifications/notification_service.dart';
import 'package:serviflow/core/router/app_router.dart';
import 'package:serviflow/core/storage/local_cache_service.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/features/booking/presentation/booking_provider.dart';
import 'package:serviflow/features/profile/presentation/settings_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  await LocalCacheService.init();

  final container = ProviderContainer();
  await container.read(notificationServiceProvider).init();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ServiFlowApp(),
    ),
  );
}

class ServiFlowApp extends ConsumerWidget {
  const ServiFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    // Activate 30-second booking status polling when a customer is signed in.
    ref.watch(myBookingsProvider);

    return MaterialApp.router(
      title: 'ServiFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(locale: locale),
      darkTheme: AppTheme.dark(locale: locale),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
