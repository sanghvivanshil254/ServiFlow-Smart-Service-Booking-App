import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

final localCacheProvider = Provider<LocalCacheService>(
  (ref) => LocalCacheService(),
);

class LocalCacheService {
  static const boxName = 'serviflow_cache';
  static const _servicesKey = 'cached_services';
  static const _categoriesKey = 'cached_categories';
  static const _bookingsKey = 'cached_bookings';
  static const _themeModeKey = 'theme_mode';
  static const _localeKey = 'locale_code';
  static const _recentSearchesKey = 'recent_searches';
  static const _seenStatusesKey = 'seen_booking_statuses';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(boxName);
  }

  Box<String>? get _box => Hive.isBoxOpen(boxName) ? Hive.box<String>(boxName) : null;

  dynamic _readJson(String key) {
    final raw = _box?.get(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  List<Map<String, dynamic>> _readMapList(String key) {
    final decoded = _readJson(key);
    return decoded is List ? decoded.whereType<Map<String, dynamic>>().toList() : [];
  }

  List<String> _readStringList(String key) {
    final decoded = _readJson(key);
    return decoded is List ? decoded.whereType<String>().toList() : [];
  }

  Future<void> saveServices(List<Map<String, dynamic>> services) async {
    await _box?.put(_servicesKey, jsonEncode(services));
  }

  List<Map<String, dynamic>> getCachedServices() => _readMapList(_servicesKey);

  Future<void> saveServiceDetail(String id, Map<String, dynamic> service) async {
    await _box?.put('cached_service_detail_$id', jsonEncode(service));
  }

  Map<String, dynamic>? getCachedServiceDetail(String id) {
    final decoded = _readJson('cached_service_detail_$id');
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  Future<void> saveCategories(List<String> categories) async {
    await _box?.put(_categoriesKey, jsonEncode(categories));
  }

  List<String> getCachedCategories() => _readStringList(_categoriesKey);

  Future<void> saveBookings(List<Map<String, dynamic>> bookings) async {
    await _box?.put(_bookingsKey, jsonEncode(bookings));
  }

  List<Map<String, dynamic>> getCachedBookings() => _readMapList(_bookingsKey);

  Future<void> saveThemeMode(ThemeMode mode) async {
    await _box?.put(_themeModeKey, mode.name);
  }

  ThemeMode getThemeMode() {
    final raw = _box?.get(_themeModeKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveLocaleCode(String code) async {
    await _box?.put(_localeKey, code);
  }

  String getLocaleCode() => _box?.get(_localeKey) ?? 'en';

  Future<void> addRecentSearch(String term) async {
    final cleaned = term.trim();
    if (cleaned.isEmpty) return;
    final list = getRecentSearches()
      ..removeWhere((item) => item.toLowerCase() == cleaned.toLowerCase())
      ..insert(0, cleaned);
    if (list.length > 5) list.removeRange(5, list.length);
    await _box?.put(_recentSearchesKey, jsonEncode(list));
  }

  List<String> getRecentSearches() => _readStringList(_recentSearchesKey);

  Future<void> saveSeenStatuses(Map<String, String> statuses) async {
    await _box?.put(_seenStatusesKey, jsonEncode(statuses));
  }

  Map<String, String> getSeenStatuses() {
    final decoded = _readJson(_seenStatusesKey);
    return decoded is Map<String, dynamic>
        ? decoded.map((k, v) => MapEntry(k, v.toString()))
        : {};
  }

  Future<void> clearUserSessionCaches() async {
    await _box?.delete(_bookingsKey);
    await _box?.delete(_seenStatusesKey);
  }

  /// Defaults to `true` when Hive isn't opened (e.g. headless widget tests) so tests aren't blocked.
  bool hasSeenTour(String role) {
    final box = _box;
    if (box == null) return true;
    return box.get('tour_seen_$role') == '1';
  }

  Future<void> markTourSeen(String role) async {
    await _box?.put('tour_seen_$role', '1');
  }

  Future<void> resetTourSeen(String role) async {
    await _box?.delete('tour_seen_$role');
  }
}
