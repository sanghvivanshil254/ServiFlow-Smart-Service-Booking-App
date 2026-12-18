import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/config/app_config.dart';
import 'package:serviflow/core/network/app_exception.dart';
import 'package:serviflow/core/storage/secure_storage_service.dart';

typedef UnauthorizedHandler = Future<void> Function();

final unauthorizedHandlerProvider = StateProvider<UnauthorizedHandler?>((ref) => null);

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.readToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          final isAuthAttempt = error.requestOptions.path.endsWith('/api/auth/login') ||
              error.requestOptions.path.endsWith('/api/auth/register');
          if (!isAuthAttempt) {
            await storage.clearToken();
            final onUnauthorized = ref.read(unauthorizedHandlerProvider);
            if (onUnauthorized != null) {
              await onUnauthorized();
            }
          }
        }
        handler.reject(
          DioException(
            requestOptions: error.requestOptions,
            response: error.response,
            type: error.type,
            error: AppException.fromDio(error),
          ),
        );
      },
    ),
  );

  return dio;
});

AppException unwrapDioError(Object error) {
  if (error is AppException) return error;
  if (error is DioException) {
    final inner = error.error;
    if (inner is AppException) return inner;
    return AppException.fromDio(error);
  }
  return AppException(message: error.toString(), code: 'UNKNOWN_ERROR');
}
