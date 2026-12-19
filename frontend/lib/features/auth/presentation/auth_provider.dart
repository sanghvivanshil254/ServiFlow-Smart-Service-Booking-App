import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/network/dio_client.dart';
import 'package:serviflow/core/storage/local_cache_service.dart';
import 'package:serviflow/core/storage/secure_storage_service.dart';
import 'package:serviflow/features/auth/data/auth_models.dart';
import 'package:serviflow/features/auth/data/auth_repository.dart';
import 'package:serviflow/features/booking/presentation/job_bag_provider.dart';

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthUser?>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() async {
    Future.microtask(() {
      ref.read(unauthorizedHandlerProvider.notifier).state = forceLogoutLocally;
    });
    final storage = ref.read(secureStorageProvider);
    final token = await storage.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }
    try {
      return await ref.read(authRepositoryProvider).me();
    } catch (e) {
      // Keep token and offline caches on transient network failures.
      if (!unwrapDioError(e).isOffline) {
        await storage.clearToken();
        await ref.read(localCacheProvider).clearUserSessionCaches();
      }
      return null;
    }
  }

  Future<void> _persistSession(AuthSession session) async {
    await ref.read(secureStorageProvider).saveToken(session.accessToken);
    state = AsyncData(session.user);
  }

  Future<void> login({required String email, required String password}) async {
    await _persistSession(
      await ref.read(authRepositoryProvider).login(email: email, password: password),
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    await _persistSession(
      await ref.read(authRepositoryProvider).register(
            name: name,
            email: email,
            phone: phone,
            password: password,
          ),
    );
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    String? password,
  }) async {
    final updated = await ref.read(authRepositoryProvider).updateProfile(
          name: name,
          phone: phone,
          password: password,
        );
    state = AsyncData(updated);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    await forceLogoutLocally();
  }

  Future<void> forceLogoutLocally() async {
    await ref.read(secureStorageProvider).clearToken();
    await ref.read(localCacheProvider).clearUserSessionCaches();
    ref.read(jobBagProvider.notifier).clear();
    state = const AsyncData(null);
  }
}
