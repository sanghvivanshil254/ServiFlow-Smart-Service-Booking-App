import 'package:dio/dio.dart';

class AppException implements Exception {
  final String message;
  final String code;
  final int? statusCode;
  final bool isOffline;

  const AppException({
    required this.message,
    required this.code,
    this.statusCode,
    this.isOffline = false,
  });

  factory AppException.fromDio(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const AppException(
        message: 'Cannot reach server. Check your connection and try again.',
        code: 'NETWORK_ERROR',
        isOffline: true,
      );
    }

    final response = error.response;
    final status = response?.statusCode;
    final data = response?.data;

    if (data is Map<String, dynamic>) {
      final detail = data['detail']?.toString() ?? 'Request failed';
      final code = data['code']?.toString() ?? 'HTTP_${status ?? 0}';
      return AppException(
        message: detail,
        code: code,
        statusCode: status,
      );
    }

    return AppException(
      message: error.message ?? 'Unexpected network error',
      code: 'HTTP_${status ?? 0}',
      statusCode: status,
    );
  }

  @override
  String toString() => message;
}
