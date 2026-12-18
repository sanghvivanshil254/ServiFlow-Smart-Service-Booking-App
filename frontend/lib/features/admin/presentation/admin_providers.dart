import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/features/admin/data/admin_repository.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/services/data/service_models.dart';

final adminBookingFilterProvider = StateProvider<String>((ref) => 'all');

final adminServicesProvider = FutureProvider<List<ServiceModel>>((ref) {
  return ref.watch(adminRepositoryProvider).fetchAllServices();
});

final adminAllBookingsProvider = FutureProvider<List<BookingModel>>((ref) {
  return ref.watch(adminRepositoryProvider).fetchBookings();
});

final adminFilteredBookingsProvider = FutureProvider<List<BookingModel>>((ref) {
  final filter = ref.watch(adminBookingFilterProvider);
  return ref.watch(adminRepositoryProvider).fetchBookings(status: filter);
});
