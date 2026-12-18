import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/services/data/service_models.dart';
import 'package:serviflow/features/services/data/services_repository.dart';
import 'package:serviflow/features/services/presentation/services_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  Timer? _debounce;
  List<ServiceSuggestion> _suggestions = [];
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      if (mounted) setState(() => _showSuggestions = _searchFocus.hasFocus);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      ref.read(searchQueryProvider.notifier).state = value.trim();
      if (value.trim().isNotEmpty) {
        final items = await ref.read(servicesRepositoryProvider).fetchSuggestions(value);
        if (mounted) setState(() => _suggestions = items);
      } else {
        if (mounted) setState(() => _suggestions = []);
      }
    });
  }

  Future<void> _applySearchTerm(String term) async {
    _searchCtrl.text = term;
    _searchFocus.unfocus();
    setState(() => _showSuggestions = false);
    await ref.read(recentSearchesProvider.notifier).add(term);
    ref.read(searchQueryProvider.notifier).state = term.trim();
  }

  Future<void> _refresh() async {
    ref.invalidate(categoriesProvider);
    ref.invalidate(servicesListProvider);
    await ref.read(servicesListProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final categoriesAsync = ref.watch(categoriesProvider);
    final servicesAsync = ref.watch(servicesListProvider);
    final selectedCat = ref.watch(selectedCategoryProvider);
    final searchTerm = ref.watch(searchQueryProvider);
    final recentSearches = ref.watch(recentSearchesProvider);

    final categories = ['All', ...(categoriesAsync.valueOrNull?.data ?? [])];
    final isOffline = (servicesAsync.valueOrNull?.fromCache ?? false) ||
        (categoriesAsync.valueOrNull?.fromCache ?? false);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.home_repair_service_rounded, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              l10n.appTitle,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              focusNode: _searchFocus,
              onChanged: _onSearchChanged,
              onSubmitted: _applySearchTerm,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _suggestions = []);
                          ref.read(searchQueryProvider.notifier).state = '';
                        },
                      )
                    : null,
              ),
            ),
          ),
          if (_showSuggestions &&
              ((_searchCtrl.text.trim().isEmpty && recentSearches.isNotEmpty) ||
                  _suggestions.isNotEmpty))
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              constraints: const BoxConstraints(maxHeight: 230),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.3)),
              ),
              child: ListView(
                shrinkWrap: true,
                children: [
                  if (_searchCtrl.text.trim().isEmpty && recentSearches.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
                      child: Text(
                        l10n.recentSearches,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    ...recentSearches.map(
                      (term) => ListTile(
                        dense: true,
                        leading: const Icon(Icons.history_rounded, size: 18),
                        title: Text(term),
                        onTap: () => _applySearchTerm(term),
                      ),
                    ),
                  ],
                  if (_suggestions.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
                      child: Text(
                        l10n.suggestions,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    ..._suggestions.map(
                      (s) => ListTile(
                        dense: true,
                        leading: Icon(categoryIcon(s.category), size: 18, color: AppColors.primary),
                        title: Text(s.title),
                        subtitle: Text(s.category),
                        trailing: Text(
                          Formatters.rupee(s.price),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        onTap: () => _applySearchTerm(s.title),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final isSelected = selectedCat == cat;
                return ChoiceChip(
                  label: Text(cat == 'All' ? l10n.allCategory : cat),
                  selected: isSelected,
                  onSelected: (_) {
                    ref.read(selectedCategoryProvider.notifier).state = cat;
                  },
                );
              },
            ),
          ),
          Expanded(
            child: servicesAsync.when(
              loading: () => const SkeletonListView(),
              error: (err, _) => ErrorStateView(
                message: err.toString(),
                onRetry: () => ref.invalidate(servicesListProvider),
              ),
              data: (result) {
                final items = result.data;
                if (items.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.search_off_rounded,
                    message: searchTerm.isNotEmpty
                        ? 'No services match "$searchTerm"'
                        : l10n.emptyServices,
                    actionLabel: l10n.retryButton,
                    onAction: _refresh,
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: items.length + (isOffline ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (isOffline && index == 0) {
                        return const OfflineBanner();
                      }
                      final service = items[isOffline ? index - 1 : index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ServiceCard(
                          service: service,
                          onTap: () => context.push('/services/${service.id}', extra: service),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback onTap;

  const _ServiceCard({required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 88,
                  height: 88,
                  child: CachedNetworkImage(
                    imageUrl: service.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      child: Icon(categoryIcon(service.category), color: AppColors.primary),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      child: Icon(categoryIcon(service.category), size: 32, color: AppColors.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        service.category,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      service.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          Formatters.rupee(service.price),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(Icons.schedule_rounded,
                            size: 14, color: Theme.of(context).colorScheme.outline),
                        const SizedBox(width: 4),
                        Text(
                          Formatters.duration(service.durationMins),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
