import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/network/dio_client.dart';
import 'package:serviflow/core/storage/local_cache_service.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/services/data/services_repository.dart';

final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => BookingRepository(
    ref.watch(dioProvider),
    ref.watch(localCacheProvider),
  ),
);

class BookingRepository {
  final Dio _dio;
  final LocalCacheService _cache;

  BookingRepository(this._dio, this._cache);

  Future<List<SlotStatus>> fetchSlots({
    required String serviceId,
    required String date,
  }) async {
    try {
      final res = await _dio.get(
        '/api/bookings/slots',
        queryParameters: {'service_id': serviceId, 'date': date},
      );
      return (res.data as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(SlotStatus.fromJson)
          .toList();
    } catch (e) {
      throw unwrapDioError(e);
    }
  }

  Future<BookingModel> createBooking({
    required String serviceId,
    required String bookingDate,
    required String timeSlot,
    required String address,
    String notes = '',
  }) async {
    try {
      final res = await _dio.post(
        '/api/bookings',
        data: {
          'service_id': serviceId,
          'booking_date': bookingDate,
          'time_slot': timeSlot,
          'address': address.trim(),
          'notes': notes.trim(),
        },
      );
      return BookingModel.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw unwrapDioError(e);
    }
  }

  Future<CatalogResult<List<BookingModel>>> fetchMyBookings() async {
    try {
      final res = await _dio.get('/api/bookings/my');
      final raw = (res.data as List<dynamic>).cast<Map<String, dynamic>>();
      await _cache.saveBookings(raw);
      return CatalogResult(raw.map(BookingModel.fromJson).toList());
    } catch (e) {
      final err = unwrapDioError(e);
      if (err.isOffline) {
        final cached = _cache.getCachedBookings();
        if (cached.isNotEmpty) {
          return CatalogResult(
            cached.map(BookingModel.fromJson).toList(),
            fromCache: true,
          );
        }
      }
      throw err;
    }
  }

  Future<BookingModel> cancelBooking(String bookingId) async {
    try {
      final res = await _dio.patch('/api/bookings/$bookingId/cancel');
      return BookingModel.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw unwrapDioError(e);
    }
  }
}
