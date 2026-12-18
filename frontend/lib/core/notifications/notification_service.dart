import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/storage/local_cache_service.dart';
import 'package:serviflow/l10n/app_localizations.dart';

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(ref.watch(localCacheProvider)),
);

class NotificationService {
  final LocalCacheService _cache;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  NotificationService([LocalCacheService? cache]) : _cache = cache ?? LocalCacheService();

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);

    final androidImpl =
        _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
    _initialized = true;
  }

  /// Builds localized notification title and body using the persisted Hive locale code.
  @visibleForTesting
  Future<({String title, String body})> buildLocalizedContent({
    required String serviceTitle,
    required String newStatus,
    String? localeCode,
  }) async {
    final rawCode = (localeCode ?? _cache.getLocaleCode()).toLowerCase();
    final safeCode = rawCode == 'gu' ? 'gu' : 'en';
    final l10n = await AppLocalizations.delegate.load(Locale(safeCode));
    final localizedStatus = switch (newStatus.toLowerCase()) {
      'pending' => l10n.statusPending,
      'approved' => l10n.statusApproved,
      'completed' => l10n.statusCompleted,
      'rejected' => l10n.statusRejected,
      'cancelled' => l10n.statusCancelled,
      _ => newStatus,
    };
    return (
      title: l10n.notificationBookingStatusTitle(localizedStatus),
      body: l10n.notificationBookingStatusBody(serviceTitle, localizedStatus),
    );
  }

  Future<void> showBookingStatusChanged({
    required int id,
    required String serviceTitle,
    required String newStatus,
  }) async {
    if (!_initialized || kIsWeb) return;
    final content = await buildLocalizedContent(
      serviceTitle: serviceTitle,
      newStatus: newStatus,
    );
    const androidDetails = AndroidNotificationDetails(
      'serviflow_booking_status',
      'Booking Status Updates',
      channelDescription: 'Notifications when an admin updates your booking status',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(
      id,
      content.title,
      content.body,
      details,
    );
  }
}
