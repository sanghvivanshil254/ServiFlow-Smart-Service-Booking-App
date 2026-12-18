import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/features/services/data/service_models.dart';

/// Holds customer-selected services across rooms and trade categories for bundle booking.
final jobBagProvider = StateNotifierProvider<JobBagNotifier, List<ServiceModel>>(
  (ref) => JobBagNotifier(),
);

class JobBagNotifier extends StateNotifier<List<ServiceModel>> {
  static const int maxItems = 10;

  JobBagNotifier() : super(const []);

  bool contains(String serviceId) => state.any((s) => s.id == serviceId);

  bool toggle(ServiceModel service) {
    if (contains(service.id)) {
      state = state.where((s) => s.id != service.id).toList(growable: false);
      return false;
    }
    if (state.length >= maxItems) return false;
    state = [...state, service];
    return true;
  }

  void remove(String serviceId) {
    if (!contains(serviceId)) return;
    state = state.where((s) => s.id != serviceId).toList(growable: false);
  }

  void clear() {
    if (state.isNotEmpty) {
      state = const [];
    }
  }
}
