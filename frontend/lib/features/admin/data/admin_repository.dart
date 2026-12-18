import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/network/dio_client.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/features/services/data/service_models.dart';

List<String> allowedNextStatuses(String currentStatus) {
  return switch (currentStatus.toLowerCase()) {
    'pending' => const ['approved', 'rejected'],
    'approved' => const ['completed', 'rejected'],
    _ => const [],
  };
}

final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => AdminRepository(ref.watch(dioProvider)),
);

class AdminRepository {
  final Dio _dio;

  AdminRepository(this._dio);

  Future<List<ServiceModel>> fetchAllServices() async {
    try {
      final res = await _dio.get('/api/admin/services');
      return (res.data as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(ServiceModel.fromJson)
          .toList();
    } catch (e) {
      throw unwrapDioError(e);
    }
  }

  Future<ServiceModel> createService({
    required String title,
    required String category,
    required String description,
    required double price,
    required int durationMins,
    required String imageUrl,
  }) async {
    try {
      final res = await _dio.post(
        '/api/admin/services',
        data: {
          'title': title.trim(),
          'category': category.trim(),
          'description': description.trim(),
          'price': price,
          'duration_mins': durationMins,
          'image_url': imageUrl.trim(),
        },
      );
      return ServiceModel.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw unwrapDioError(e);
    }
  }

  Future<ServiceModel> updateService({
    required String id,
    required String title,
    required String category,
    required String description,
    required double price,
    required int durationMins,
    required String imageUrl,
    required bool isActive,
  }) async {
    try {
      final res = await _dio.put(
        '/api/admin/services/$id',
        data: {
          'title': title.trim(),
          'category': category.trim(),
          'description': description.trim(),
          'price': price,
          'duration_mins': durationMins,
          'image_url': imageUrl.trim(),
          'is_active': isActive,
        },
      );
      return ServiceModel.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw unwrapDioError(e);
    }
  }

  Future<ServiceModel> softDeleteService(String id) async {
    try {
      final res = await _dio.delete('/api/admin/services/$id');
      return ServiceModel.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw unwrapDioError(e);
    }
  }

  Future<List<BookingModel>> fetchBookings({String? status}) async {
    try {
      final res = await _dio.get(
        '/api/admin/bookings',
        queryParameters: {
          if (status != null && status.isNotEmpty && status != 'all') 'status': status,
        },
      );
      return (res.data as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(BookingModel.fromJson)
          .toList();
    } catch (e) {
      throw unwrapDioError(e);
    }
  }

  Future<BookingModel> updateBookingStatus({
    required String bookingId,
    required String status,
  }) async {
    try {
      final res = await _dio.patch(
        '/api/admin/bookings/$bookingId/status',
        data: {'status': status},
      );
      return BookingModel.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw unwrapDioError(e);
    }
  }
}
