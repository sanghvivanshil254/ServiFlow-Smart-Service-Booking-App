import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/network/dio_client.dart';
import 'package:serviflow/core/storage/local_cache_service.dart';
import 'package:serviflow/features/services/data/service_models.dart';

class CatalogResult<T> {
  final T data;
  final bool fromCache;

  const CatalogResult(this.data, {this.fromCache = false});
}

final servicesRepositoryProvider = Provider<ServicesRepository>(
  (ref) => ServicesRepository(
    ref.watch(dioProvider),
    ref.watch(localCacheProvider),
  ),
);

class ServicesRepository {
  final Dio _dio;
  final LocalCacheService _cache;

  ServicesRepository(this._dio, this._cache);

  Future<CatalogResult<List<ServiceModel>>> fetchServices({
    String? search,
    String? category,
  }) async {
    final cleanSearch = search?.trim() ?? '';
    final cleanCat = (category == null || category == 'All') ? '' : category.trim();

    try {
      final res = await _dio.get(
        '/api/services',
        queryParameters: {
          if (cleanSearch.isNotEmpty) 'search': cleanSearch,
          if (cleanCat.isNotEmpty) 'category': cleanCat,
        },
      );
      final rawList = (res.data as List<dynamic>).cast<Map<String, dynamic>>();
      if (cleanSearch.isEmpty && cleanCat.isEmpty) {
        await _cache.saveServices(rawList);
      }
      return CatalogResult(rawList.map(ServiceModel.fromJson).toList());
    } catch (e) {
      final err = unwrapDioError(e);
      if (err.isOffline) {
        final rawCached = _cache.getCachedServices();
        if (rawCached.isNotEmpty) {
          final q = cleanSearch.toLowerCase();
          final cat = cleanCat.toLowerCase();
          final filtered = rawCached.map(ServiceModel.fromJson).where((s) {
            final matchesCat = cat.isEmpty || s.category.toLowerCase() == cat;
            final matchesSearch = q.isEmpty ||
                s.title.toLowerCase().contains(q) ||
                s.category.toLowerCase().contains(q) ||
                s.description.toLowerCase().contains(q);
            return matchesCat && matchesSearch;
          }).toList();
          return CatalogResult(filtered, fromCache: true);
        }
      }
      throw err;
    }
  }

  Future<CatalogResult<List<String>>> fetchCategories() async {
    try {
      final res = await _dio.get('/api/services/categories');
      final list = (res.data as List<dynamic>).map((e) => e.toString()).toList();
      await _cache.saveCategories(list);
      return CatalogResult(list);
    } catch (e) {
      final err = unwrapDioError(e);
      if (err.isOffline) {
        final cached = _cache.getCachedCategories();
        if (cached.isNotEmpty) {
          return CatalogResult(cached, fromCache: true);
        }
      }
      throw err;
    }
  }

  Future<List<ServiceSuggestion>> fetchSuggestions(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];
    try {
      final res = await _dio.get(
        '/api/services/suggestions',
        queryParameters: {'q': trimmed},
      );
      return (res.data as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(ServiceSuggestion.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<CatalogResult<ServiceModel>> fetchServiceById(String id) async {
    try {
      final res = await _dio.get('/api/services/$id');
      final raw = res.data as Map<String, dynamic>;
      await _cache.saveServiceDetail(id, raw);
      return CatalogResult(ServiceModel.fromJson(raw));
    } catch (e) {
      final err = unwrapDioError(e);
      if (err.isOffline) {
        final detailCached = _cache.getCachedServiceDetail(id);
        if (detailCached != null) {
          return CatalogResult(ServiceModel.fromJson(detailCached), fromCache: true);
        }
        final cached = _cache
            .getCachedServices()
            .map(ServiceModel.fromJson)
            .where((s) => s.id == id)
            .toList();
        if (cached.isNotEmpty) {
          return CatalogResult(cached.first, fromCache: true);
        }
      }
      throw err;
    }
  }
}
