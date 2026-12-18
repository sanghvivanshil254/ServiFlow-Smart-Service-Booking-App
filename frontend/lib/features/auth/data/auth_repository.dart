import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/network/dio_client.dart';
import 'package:serviflow/features/auth/data/auth_models.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  Future<AuthSession> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final res = await _dio.post(
        '/api/auth/register',
        data: {
          'name': name.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'password': password,
        },
      );
      return AuthSession.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw unwrapDioError(e);
    }
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _dio.post(
        '/api/auth/login',
        data: {
          'email': email.trim(),
          'password': password,
        },
      );
      return AuthSession.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw unwrapDioError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/api/auth/logout');
    } catch (_) {
      // Logout is stateless on backend; local token clearance always proceeds.
    }
  }

  Future<AuthUser> me() async {
    try {
      final res = await _dio.get('/api/auth/me');
      return AuthUser.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw unwrapDioError(e);
    }
  }

  Future<AuthUser> updateProfile({
    required String name,
    required String phone,
    String? password,
  }) async {
    try {
      final payload = <String, dynamic>{
        'name': name.trim(),
        'phone': phone.trim(),
      };
      if (password != null && password.isNotEmpty) {
        payload['password'] = password;
      }
      final res = await _dio.put('/api/auth/profile', data: payload);
      return AuthUser.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw unwrapDioError(e);
    }
  }
}
