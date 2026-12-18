import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviflow/core/widgets/jobcard/tour_provider.dart';
import 'package:serviflow/features/admin/presentation/admin_bookings_screen.dart';
import 'package:serviflow/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:serviflow/features/admin/presentation/admin_services_screen.dart';
import 'package:serviflow/features/auth/data/auth_models.dart';
import 'package:serviflow/features/auth/presentation/auth_provider.dart';
import 'package:serviflow/features/auth/presentation/login_screen.dart';
import 'package:serviflow/features/auth/presentation/register_screen.dart';
import 'package:serviflow/features/auth/presentation/splash_screen.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/booking/presentation/book_service_screen.dart';
import 'package:serviflow/features/booking/presentation/booking_confirmation_screen.dart';
import 'package:serviflow/features/booking/presentation/booking_history_screen.dart';
import 'package:serviflow/features/profile/presentation/profile_screen.dart';
import 'package:serviflow/features/services/data/service_models.dart';
import 'package:serviflow/features/services/presentation/home_screen.dart';
import 'package:serviflow/features/services/presentation/service_detail_screen.dart';
import 'package:serviflow/l10n/app_localizations.dart';

String? computeAuthRedirect({
  required bool isLoading,
  required AuthUser? user,
  required String location,
}) {
  if (isLoading) {
    return location == '/splash' ? null : '/splash';
  }

  final isAuthRoute = location == '/login' || location == '/register' || location == '/splash';

  if (user == null) {
    return (location == '/login' || location == '/register') ? null : '/login';
  }

  if (user.isAdmin) {
    if (isAuthRoute || !location.startsWith('/admin')) {
      return '/admin';
    }
    return null;
  }

  // Customer guard: never allow access to /admin*
  if (isAuthRoute || location.startsWith('/admin')) {
    return '/home';
  }
  return null;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (_, state) => computeAuthRedirect(
      isLoading: authState.isLoading,
      user: authState.valueOrNull,
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, __, navigationShell) => _CustomerShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/home', builder: (_, __) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/bookings', builder: (_, __) => const BookingHistoryScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen())],
          ),
        ],
      ),
      GoRoute(
        path: '/services/:id',
        builder: (_, state) => ServiceDetailScreen(
          serviceId: state.pathParameters['id']!,
          initialService: state.extra as ServiceModel?,
        ),
      ),
      GoRoute(
        path: '/book/:id',
        builder: (_, state) => BookServiceScreen(
          serviceId: state.pathParameters['id']!,
          initialService: state.extra as ServiceModel?,
        ),
      ),
      GoRoute(
        path: '/book-bundle',
        redirect: (_, state) =>
            state.extra is List<ServiceModel> && (state.extra as List<ServiceModel>).isNotEmpty
                ? null
                : '/home',
        builder: (_, state) {
          final services = state.extra as List<ServiceModel>;
          return BookServiceScreen(
            serviceId: services.first.id,
            initialService: services.first,
            initialServices: services,
          );
        },
      ),
      GoRoute(
        path: '/booking-confirmed',
        redirect: (_, state) {
          final extra = state.extra;
          final hasOne = extra is BookingModel;
          final hasMany = extra is List<BookingModel> && extra.isNotEmpty;
          return (hasOne || hasMany) ? null : '/bookings';
        },
        builder: (_, state) {
          final extra = state.extra;
          if (extra is List<BookingModel>) {
            return BookingConfirmationScreen(bookings: extra);
          }
          return BookingConfirmationScreen(booking: extra as BookingModel?);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, __, navigationShell) => _AdminShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/admin', builder: (_, __) => const AdminDashboardScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/admin/services', builder: (_, __) => const AdminServicesScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/admin/bookings', builder: (_, __) => const AdminBookingsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/admin/profile', builder: (_, __) => const ProfileScreen())],
          ),
        ],
      ),
    ],
  );
});

class _CustomerShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const _CustomerShell({required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final navKeys = ref.watch(tourNavKeysProvider);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        key: navKeys.customerNavBarKey,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (idx) =>
            navigationShell.goBranch(idx, initialLocation: idx == navigationShell.currentIndex),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), label: l10n.navHome),
          NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined), label: l10n.navBookings),
          NavigationDestination(icon: const Icon(Icons.person_outline), label: l10n.navProfile),
        ],
      ),
    );
  }
}

class _AdminShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const _AdminShell({required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final navKeys = ref.watch(tourNavKeysProvider);
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        key: navKeys.adminNavBarKey,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (idx) =>
            navigationShell.goBranch(idx, initialLocation: idx == navigationShell.currentIndex),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.dashboard_outlined), label: l10n.navDashboard),
          NavigationDestination(
              icon: const Icon(Icons.build_outlined), label: l10n.navServices),
          NavigationDestination(
              icon: const Icon(Icons.list_alt_outlined), label: l10n.navAdminJobs),
          NavigationDestination(icon: const Icon(Icons.person_outline), label: l10n.navProfile),
        ],
      ),
    );
  }
}
