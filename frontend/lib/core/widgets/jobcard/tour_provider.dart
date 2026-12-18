import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shared navigation keys so the interactive app tour can highlight bottom-nav tabs.
class TourNavKeys {
  final customerNavBarKey = GlobalKey();
  final adminNavBarKey = GlobalKey();
}

final tourNavKeysProvider = Provider<TourNavKeys>((ref) => TourNavKeys());

/// Incremented when a user taps "App tour" from Profile or the header help icon to replay the tour.
final customerTourTriggerProvider = StateProvider<int>((ref) => 0);
final adminTourTriggerProvider = StateProvider<int>((ref) => 0);
