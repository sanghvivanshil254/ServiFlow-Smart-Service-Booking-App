import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/notifications/notification_service.dart';
import 'package:serviflow/core/storage/local_cache_service.dart';
import 'package:serviflow/features/auth/presentation/auth_provider.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/booking/data/booking_repository.dart';
import 'package:serviflow/features/services/data/services_repository.dart';

final slotsProvider = FutureProvider.autoDispose
    .family<List<SlotStatus>, ({String serviceId, String date})>((ref, args) {
  return ref
      .watch(bookingRepositoryProvider)
      .fetchSlots(serviceId: args.serviceId, date: args.date);
});

final myBookingsProvider =
    AsyncNotifierProvider<MyBookingsNotifier, CatalogResult<List<BookingModel>>>(
  MyBookingsNotifier.new,
);

class MyBookingsNotifier extends AsyncNotifier<CatalogResult<List<BookingModel>>> {
  Timer? _pollTimer;
  _BookingsLifecycleObserver? _lifecycleObserver;
  bool _isPaused = false;

  @visibleForTesting
  bool get isPollingActive => _pollTimer?.isActive ?? false;

  @override
  Future<CatalogResult<List<BookingModel>>> build() async {
    _lifecycleObserver?.dispose();
    _lifecycleObserver = _BookingsLifecycleObserver(
      onPause: pausePolling,
      onResume: resumePolling,
    );
    ref.onDispose(() {
      _pollTimer?.cancel();
      _pollTimer = null;
      _lifecycleObserver?.dispose();
      _lifecycleObserver = null;
    });

    final user = ref.watch(authProvider).valueOrNull;
    if (user == null || user.isAdmin) {
      pausePolling();
      return const CatalogResult([]);
    }

    _isPaused = false;
    _startPolling();
    return _fetchAndDetectChanges();
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 30), (_) async {
      await refreshSilently();
    });
  }

  void pausePolling() {
    _isPaused = true;
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<void> resumePolling() async {
    final user = ref.read(authProvider).valueOrNull;
    if (user == null || user.isAdmin) return;
    _isPaused = false;
    _startPolling();
    await refreshSilently();
  }

  Future<CatalogResult<List<BookingModel>>> _fetchAndDetectChanges() async {
    final res = await ref.read(bookingRepositoryProvider).fetchMyBookings();
    if (!res.fromCache) {
      await _checkStatusNotifications(res.data);
    }
    return res;
  }

  Future<void> _checkStatusNotifications(List<BookingModel> bookings) async {
    final cache = ref.read(localCacheProvider);
    final prev = cache.getSeenStatuses();
    final next = <String, String>{};
    final notifier = ref.read(notificationServiceProvider);

    for (final b in bookings) {
      next[b.id] = b.status;
      final oldStatus = prev[b.id];
      if (oldStatus != null && oldStatus != b.status) {
        await notifier.showBookingStatusChanged(
          id: b.id.hashCode & 0x7fffffff,
          serviceTitle: b.service?.title ?? 'your service',
          newStatus: b.status,
        );
      }
    }
    await cache.saveSeenStatuses(next);
  }

  Future<void> refreshSilently() async {
    if (_isPaused) return;
    try {
      final updated = await _fetchAndDetectChanges();
      state = AsyncData(updated);
    } catch (_) {
      // Silent background poll preserves current state on transient failure.
    }
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetchAndDetectChanges);
  }

  Future<void> cancelBooking(String bookingId) async {
    await ref.read(bookingRepositoryProvider).cancelBooking(bookingId);
    await reload();
  }
}

class _BookingsLifecycleObserver with WidgetsBindingObserver {
  final VoidCallback onPause;
  final Future<void> Function() onResume;

  _BookingsLifecycleObserver({required this.onPause, required this.onResume}) {
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        onPause();
      case AppLifecycleState.resumed:
        unawaited(onResume());
      case AppLifecycleState.inactive:
        break;
    }
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }
}
