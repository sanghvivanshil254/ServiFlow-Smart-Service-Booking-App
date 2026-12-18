import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/storage/local_cache_service.dart';
import 'package:serviflow/features/services/data/service_models.dart';
import 'package:serviflow/features/services/data/services_repository.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedCategoryProvider = StateProvider<String>((ref) => 'All');
final selectedRoomProvider = StateProvider<String?>((ref) => null);

const Map<String, Set<String>> roomCategoryMap = {
  'kitchen': {'Home Cleaning', 'Plumbing', 'AC & Appliance Repair'},
  'bathroom': {'Plumbing', 'Home Cleaning'},
  'living': {'AC & Appliance Repair', 'Electrical', 'Carpentry'},
  'bedroom': {'Electrical', 'Salon at Home', 'Carpentry'},
};

List<ServiceModel> filterServicesForRoom(List<ServiceModel> services, String roomKey) {
  final allowed = roomCategoryMap[roomKey];
  if (allowed == null) return const [];
  return services.where((s) => allowed.contains(s.category)).toList();
}

final categoriesProvider = FutureProvider<CatalogResult<List<String>>>((ref) {
  return ref.watch(servicesRepositoryProvider).fetchCategories();
});

final servicesListProvider = FutureProvider<CatalogResult<List<ServiceModel>>>((ref) {
  final search = ref.watch(searchQueryProvider);
  final category = ref.watch(selectedCategoryProvider);
  return ref.watch(servicesRepositoryProvider).fetchServices(
        search: search,
        category: category,
      );
});

final serviceDetailProvider =
    FutureProvider.family<CatalogResult<ServiceModel>, String>((ref, id) {
  return ref.watch(servicesRepositoryProvider).fetchServiceById(id);
});

final recentSearchesProvider = NotifierProvider<RecentSearchesNotifier, List<String>>(
  RecentSearchesNotifier.new,
);

class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => ref.read(localCacheProvider).getRecentSearches();

  Future<void> add(String term) async {
    await ref.read(localCacheProvider).addRecentSearch(term);
    state = ref.read(localCacheProvider).getRecentSearches();
  }
}
