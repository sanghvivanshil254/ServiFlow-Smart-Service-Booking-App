import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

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

  Future<void> showBookingStatusChanged({
    required int id,
    required String serviceTitle,
    required String newStatus,
  }) async {
    if (!_initialized || kIsWeb) return;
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
      'Booking $newStatus',
      'Your booking for $serviceTitle was $newStatus.',
      details,
    );
  }
}
