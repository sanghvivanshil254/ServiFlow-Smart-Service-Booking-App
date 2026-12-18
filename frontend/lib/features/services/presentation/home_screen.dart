import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviflow/core/storage/local_cache_service.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/jobcard/app_tour_overlay.dart';
import 'package:serviflow/core/widgets/jobcard/entrance_fade_slide.dart';
import 'package:serviflow/core/widgets/jobcard/house_room_picker.dart';
import 'package:serviflow/core/widgets/jobcard/job_tag.dart';
import 'package:serviflow/core/widgets/jobcard/tour_provider.dart';
import 'package:serviflow/core/widgets/jobcard/work_lamp_background.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/auth/presentation/auth_provider.dart';
import 'package:serviflow/features/booking/presentation/job_bag_provider.dart';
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
  final _searchLayerLink = LayerLink();
  final _searchTourKey = GlobalKey();
  final _houseTourKey = GlobalKey();
  final _tradesTourKey = GlobalKey();
  final _firstToggleTourKey = GlobalKey();
  final _firstCardTourKey = GlobalKey();
  Timer? _debounce;
  List<ServiceSuggestion> _suggestions = [];
  List<ServiceModel> _unfilteredCatalog = [];
  bool _showSuggestions = false;
  bool _autoTourScheduled = false;
  OverlayEntry? _tourEntry;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      if (mounted) setState(() => _showSuggestions = _searchFocus.hasFocus);
    });
  }

  @override
  void dispose() {
    _tourEntry?.remove();
    _tourEntry = null;
    _debounce?.cancel();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _startCustomerTour() {
    if (!mounted || _tourEntry != null) return;
    _searchFocus.unfocus();
    setState(() => _showSuggestions = false);
    if (ref.read(selectedRoomProvider) != null) {
      ref.read(selectedRoomProvider.notifier).state = null;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _tourEntry != null) return;
      final l10n = AppLocalizations.of(context)!;
      final navKeys = ref.read(tourNavKeysProvider);
      final steps = <AppTourStep>[
        AppTourStep(
          targetKey: _searchTourKey,
          title: l10n.tourCustSearchTitle,
          body: l10n.tourCustSearchBody,
          targetRadius: 28,
        ),
        AppTourStep(
          targetKey: _houseTourKey,
          title: l10n.tourCustRoomsTitle,
          body: l10n.tourCustRoomsBody,
          targetRadius: 18,
        ),
        AppTourStep(
          targetKey: _firstToggleTourKey,
          title: l10n.tourCustBagTitle,
          body: l10n.tourCustBagBody,
          targetRadius: 16,
          targetPadding: const EdgeInsets.all(10),
        ),
        AppTourStep(
          targetKey: _tradesTourKey,
          title: l10n.tourCustTradesTitle,
          body: l10n.tourCustTradesBody,
          targetRadius: 20,
        ),
        AppTourStep(
          targetKey: _firstCardTourKey,
          title: l10n.tourCustBookTitle,
          body: l10n.tourCustBookBody,
          targetRadius: 14,
        ),
        AppTourStep(
          targetKey: navKeys.customerNavBarKey,
          title: l10n.tourCustJobsTitle,
          body: l10n.tourCustJobsBody,
          subRectFraction: const Rect.fromLTWH(1 / 3, 0, 1 / 3, 1),
          targetRadius: 16,
          targetPadding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          scrollToTarget: false,
        ),
      ];
      _tourEntry = showJobCardAppTour(
        context,
        steps: steps,
        onFinish: () {
          _tourEntry = null;
          ref.read(localCacheProvider).markTourSeen('customer');
        },
      );
    });
  }

  void _onSearchChanged(String value) {
    setState(() {});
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
    ref.read(selectedRoomProvider.notifier).state = null;
    ref.read(searchQueryProvider.notifier).state = term.trim();
  }

  void _clearSearch() {
    _searchCtrl.clear();
    setState(() => _suggestions = []);
    ref.read(searchQueryProvider.notifier).state = '';
  }

  Future<void> _refresh() async {
    ref.invalidate(categoriesProvider);
    ref.invalidate(servicesListProvider);
    await ref.read(servicesListProvider.future);
  }

  String _firstName(String? fullName) {
    final trimmed = (fullName ?? '').trim();
    if (trimmed.isEmpty) return 'there';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  void _openJobBagSheet(BuildContext context, bool isOffline) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetCtx) => _JobBagReviewSheet(
        isOffline: isOffline,
        onProceedToBook: (services) {
          Navigator.of(sheetCtx).pop();
          context.push('/book-bundle', extra: services);
        },
      ),
    );
  }

  List<HouseRoomItem> _buildRooms(AppLocalizations l10n, List<ServiceModel> catalog) {
    return [
      HouseRoomItem(
        keyId: 'kitchen',
        label: l10n.roomKitchen,
        icon: Icons.kitchen_rounded,
        fixCount: filterServicesForRoom(catalog, 'kitchen').length,
      ),
      HouseRoomItem(
        keyId: 'bathroom',
        label: l10n.roomBathroom,
        icon: Icons.bathtub_outlined,
        fixCount: filterServicesForRoom(catalog, 'bathroom').length,
      ),
      HouseRoomItem(
        keyId: 'living',
        label: l10n.roomLiving,
        icon: Icons.chair_outlined,
        fixCount: filterServicesForRoom(catalog, 'living').length,
      ),
      HouseRoomItem(
        keyId: 'bedroom',
        label: l10n.roomBedroom,
        icon: Icons.bed_outlined,
        fixCount: filterServicesForRoom(catalog, 'bedroom').length,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final user = ref.watch(authProvider).valueOrNull;
    final categoriesAsync = ref.watch(categoriesProvider);
    final servicesAsync = ref.watch(servicesListProvider);
    final selectedCat = ref.watch(selectedCategoryProvider);
    final searchTerm = ref.watch(searchQueryProvider);
    final recentSearches = ref.watch(recentSearchesProvider);
    final selectedRoom = ref.watch(selectedRoomProvider);
    final bag = ref.watch(jobBagProvider);
    final selectedIds = bag.map((s) => s.id).toSet();

    ref.listen<int>(customerTourTriggerProvider, (prev, next) {
      if (prev != null && next > prev) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _startCustomerTour();
        });
      }
    });

    if (servicesAsync.hasValue && !_autoTourScheduled) {
      _autoTourScheduled = true;
      if (!ref.read(localCacheProvider).hasSeenTour('customer')) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _startCustomerTour();
        });
      }
    }

    final loadedServices = servicesAsync.valueOrNull?.data ?? const <ServiceModel>[];
    if (searchTerm.isEmpty && selectedCat == 'All' && loadedServices.isNotEmpty) {
      _unfilteredCatalog = loadedServices;
    }
    final catalogForRooms = _unfilteredCatalog.isNotEmpty ? _unfilteredCatalog : loadedServices;

    final categories = ['All', ...(categoriesAsync.valueOrNull?.data ?? const <String>[])];
    final isOffline = (servicesAsync.valueOrNull?.fromCache ?? false) ||
        (categoriesAsync.valueOrNull?.fromCache ?? false);

    final hasOverlayContent = _showSuggestions &&
        ((_searchCtrl.text.trim().isEmpty && recentSearches.isNotEmpty) || _suggestions.isNotEmpty);

    return Scaffold(
      body: WorkLampBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: TapRegion(
                  onTapOutside: (_) {
                    if (_searchFocus.hasFocus) {
                      _searchFocus.unfocus();
                      setState(() => _showSuggestions = false);
                    }
                  },
                  child: LayoutBuilder(
                    builder: (context, constraints) => Stack(
                      children: [
                        AnimatedSwitcher(
                          duration: (MediaQuery.maybeDisableAnimationsOf(context) ?? false)
                              ? Duration.zero
                              : const Duration(milliseconds: 220),
                          child: selectedRoom != null
                              ? _RoomServicesView(
                                  key: ValueKey('room-$selectedRoom'),
                                  roomKey: selectedRoom,
                                  rooms: _buildRooms(l10n, catalogForRooms),
                                  services: filterServicesForRoom(catalogForRooms, selectedRoom),
                                  isOffline: isOffline,
                                  selectedIds: selectedIds,
                                  onToggleService: (s) => ref.read(jobBagProvider.notifier).toggle(s),
                                  onBack: () => ref.read(selectedRoomProvider.notifier).state = null,
                                  onRefresh: _refresh,
                                )
                              : _ProblemFirstHomeBody(
                                  key: const ValueKey('home-root'),
                                  firstName: _firstName(user?.name),
                                  searchCtrl: _searchCtrl,
                                  searchFocus: _searchFocus,
                                  searchLayerLink: _searchLayerLink,
                                  onSearchChanged: _onSearchChanged,
                                  onSearchSubmitted: _applySearchTerm,
                                  onClearSearch: _clearSearch,
                                  rooms: _buildRooms(l10n, catalogForRooms),
                                  onRoomSelected: (room) {
                                    _searchFocus.unfocus();
                                    ref.read(selectedRoomProvider.notifier).state = room.keyId;
                                  },
                                  recentSearches: recentSearches,
                                  catalogForQuickJobs: catalogForRooms,
                                  onQuickJobTap: _applySearchTerm,
                                  categories: categories,
                                  selectedCategory: selectedCat,
                                  onCategorySelected: (cat) =>
                                      ref.read(selectedCategoryProvider.notifier).state = cat,
                                  searchTerm: searchTerm,
                                  servicesAsync: servicesAsync,
                                  selectedIds: selectedIds,
                                  onToggleService: (s) => ref.read(jobBagProvider.notifier).toggle(s),
                                  onStartTour: _startCustomerTour,
                                  searchTourKey: _searchTourKey,
                                  houseTourKey: _houseTourKey,
                                  tradesTourKey: _tradesTourKey,
                                  firstToggleTourKey: _firstToggleTourKey,
                                  firstCardTourKey: _firstCardTourKey,
                                  isOffline: isOffline,
                                  onRefresh: _refresh,
                                  onRetry: () => ref.invalidate(servicesListProvider),
                                ),
                        ),
                        if (hasOverlayContent && selectedRoom == null)
                          CompositedTransformFollower(
                            link: _searchLayerLink,
                            showWhenUnlinked: false,
                            offset: const Offset(0, 60),
                            child: SizedBox(
                              width: constraints.maxWidth - 32,
                              child: Material(
                                color: jc.raisedSurface,
                                elevation: 6,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side: BorderSide(color: jc.cardBorder, width: 1.5),
                                ),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxHeight: 240),
                                  child: ListView(
                                    shrinkWrap: true,
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    children: [
                                      if (_searchCtrl.text.trim().isEmpty && recentSearches.isNotEmpty) ...[
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
                                          child: Text(
                                            l10n.recentSearches.toUpperCase(),
                                            style: AppTheme.mono(context, fontSize: 10.5, color: jc.muted),
                                          ),
                                        ),
                                        ...recentSearches.map(
                                          (term) => ListTile(
                                            dense: true,
                                            leading: Icon(Icons.history_rounded, size: 18, color: jc.muted),
                                            title: Text(term),
                                            onTap: () => _applySearchTerm(term),
                                          ),
                                        ),
                                      ],
                                      if (_suggestions.isNotEmpty) ...[
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
                                          child: Text(
                                            l10n.suggestions.toUpperCase(),
                                            style: AppTheme.mono(context, fontSize: 10.5, color: jc.muted),
                                          ),
                                        ),
                                        ..._suggestions.map(
                                          (s) => ListTile(
                                            dense: true,
                                            leading:
                                                Icon(categoryIcon(s.category), size: 18, color: jc.orange),
                                            title: Text(s.title),
                                            subtitle: Text(s.category),
                                            trailing: Text(
                                              Formatters.rupee(s.price),
                                              style: AppTheme.mono(context, fontSize: 13, color: jc.ink),
                                            ),
                                            onTap: () => _applySearchTerm(s.title),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (bag.isNotEmpty)
                _JobBagBar(
                  services: bag,
                  isOffline: isOffline,
                  onReview: () => _openJobBagSheet(context, isOffline),
                  onClear: () => ref.read(jobBagProvider.notifier).clear(),
                  onBook: () => context.push('/book-bundle', extra: bag),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProblemFirstHomeBody extends StatelessWidget {
  final String firstName;
  final TextEditingController searchCtrl;
  final FocusNode searchFocus;
  final LayerLink searchLayerLink;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onClearSearch;
  final List<HouseRoomItem> rooms;
  final ValueChanged<HouseRoomItem> onRoomSelected;
  final List<String> recentSearches;
  final List<ServiceModel> catalogForQuickJobs;
  final ValueChanged<String> onQuickJobTap;
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final String searchTerm;
  final AsyncValue<CatalogResult<List<ServiceModel>>> servicesAsync;
  final Set<String> selectedIds;
  final ValueChanged<ServiceModel> onToggleService;
  final VoidCallback onStartTour;
  final GlobalKey searchTourKey;
  final GlobalKey houseTourKey;
  final GlobalKey tradesTourKey;
  final GlobalKey firstToggleTourKey;
  final GlobalKey firstCardTourKey;
  final bool isOffline;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;

  const _ProblemFirstHomeBody({
    super.key,
    required this.firstName,
    required this.searchCtrl,
    required this.searchFocus,
    required this.searchLayerLink,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.onClearSearch,
    required this.rooms,
    required this.onRoomSelected,
    required this.recentSearches,
    required this.catalogForQuickJobs,
    required this.onQuickJobTap,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.searchTerm,
    required this.servicesAsync,
    required this.selectedIds,
    required this.onToggleService,
    required this.onStartTour,
    required this.searchTourKey,
    required this.houseTourKey,
    required this.tradesTourKey,
    required this.firstToggleTourKey,
    required this.firstCardTourKey,
    required this.isOffline,
    required this.onRefresh,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final quickJobs = recentSearches.isNotEmpty
        ? recentSearches.take(3).toList()
        : catalogForQuickJobs.take(3).map((s) => s.title).toList();

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
          if (isOffline) const OfflineBanner(),
          EntranceFadeSlide(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.greetingNamaste(firstName),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: jc.muted),
                      ),
                    ),
                    IconButton(
                      onPressed: onStartTour,
                      tooltip: l10n.appTourReplay,
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                      icon: Icon(Icons.help_outline_rounded, color: jc.orange, size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                        ),
                    children: [
                      TextSpan(text: '${l10n.homeHeadlineLead}\n', style: TextStyle(color: jc.ink)),
                      TextSpan(text: l10n.homeHeadlineAccent, style: TextStyle(color: jc.orange)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            key: searchTourKey,
            child: CompositedTransformTarget(
            link: searchLayerLink,
            child: TextField(
              controller: searchCtrl,
              focusNode: searchFocus,
              onChanged: onSearchChanged,
              onSubmitted: onSearchSubmitted,
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide(color: jc.cardBorder, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide(color: jc.cardBorder, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide(color: jc.orange, width: 2),
                ),
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (searchCtrl.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: onClearSearch,
                      ),
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => searchFocus.requestFocus(),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: jc.orange,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.mic_none_rounded, size: 19, color: jc.onOrange),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.orTapRoom,
            style: AppTheme.mono(context, fontSize: 11, color: jc.muted, letterSpacing: 1.0),
          ),
          const SizedBox(height: 8),
          HouseRoomPicker(key: houseTourKey, rooms: rooms, onRoomSelected: onRoomSelected),
          if (quickJobs.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              l10n.quickJobs,
              style: AppTheme.mono(context, fontSize: 11, color: jc.muted, letterSpacing: 1.0),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: quickJobs
                  .map(
                    (job) => ActionChip(
                      label: Text(job),
                      onPressed: () => onQuickJobTap(job),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            l10n.browseByTrade,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          SizedBox(
            key: tradesTourKey,
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                return ChoiceChip(
                  label: Text(cat == 'All' ? l10n.allCategory : cat),
                  selected: selectedCategory == cat,
                  onSelected: (_) => onCategorySelected(cat),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          servicesAsync.when(
            loading: () => const SizedBox(height: 240, child: SkeletonListView(count: 3)),
            error: (err, _) => ErrorStateView(message: err.toString(), onRetry: onRetry),
            data: (result) {
              final items = result.data;
              if (items.isEmpty) {
                return EmptyStateView(
                  icon: Icons.search_off_rounded,
                  message: searchTerm.isNotEmpty
                      ? l10n.noServicesMatch(searchTerm)
                      : l10n.emptyServices,
                  actionLabel: l10n.retryButton,
                  onAction: onRefresh,
                );
              }
              return Column(
                children: List.generate(items.length, (i) {
                  final s = items[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: EntranceFadeSlide(
                      delayMs: (i.clamp(0, 6)) * 30,
                      child: JobTag(
                        key: i == 0 ? firstCardTourKey : null,
                        title: s.title,
                        metaLine:
                            '${s.category.toUpperCase()} · ${Formatters.duration(s.durationMins).toUpperCase()}',
                        priceText: Formatters.rupee(s.price),
                        imageUrl: s.imageUrl,
                        fallbackIcon: categoryIcon(s.category),
                        isSelected: selectedIds.contains(s.id),
                        toggleSemanticLabel: l10n.toggleServiceSelection(s.title),
                        toggleKey: i == 0 ? firstToggleTourKey : null,
                        onToggleSelect: () => onToggleService(s),
                        onTap: () => context.push('/services/${s.id}', extra: s),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
          ],
        ),
      ),
    );
  }
}

class _RoomServicesView extends StatelessWidget {
  final String roomKey;
  final List<HouseRoomItem> rooms;
  final List<ServiceModel> services;
  final bool isOffline;
  final Set<String> selectedIds;
  final ValueChanged<ServiceModel> onToggleService;
  final VoidCallback onBack;
  final Future<void> Function() onRefresh;

  const _RoomServicesView({
    super.key,
    required this.roomKey,
    required this.rooms,
    required this.services,
    required this.isOffline,
    required this.selectedIds,
    required this.onToggleService,
    required this.onBack,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final room = rooms.firstWhere(
      (r) => r.keyId == roomKey,
      orElse: () => rooms.first,
    );

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          if (isOffline) const OfflineBanner(),
          Align(
            alignment: Alignment.centerLeft,
            child: ActionChip(
              avatar: Icon(Icons.arrow_back_rounded, size: 18, color: jc.ink),
              label: Text(l10n.allRoomsBack),
              onPressed: onBack,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            room.label,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.pickWhatsWrong,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: jc.muted),
          ),
          const SizedBox(height: 16),
          if (services.isEmpty)
            EmptyStateView(icon: room.icon, message: l10n.emptyServices)
          else
            ...List.generate(services.length, (i) {
              final s = services[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: EntranceFadeSlide(
                  delayMs: (i.clamp(0, 6)) * 30,
                  child: JobTag(
                    title: s.title,
                    metaLine:
                        '${s.category.toUpperCase()} · ${Formatters.duration(s.durationMins).toUpperCase()}',
                    priceText: Formatters.rupee(s.price),
                    imageUrl: s.imageUrl,
                    fallbackIcon: categoryIcon(s.category),
                    isSelected: selectedIds.contains(s.id),
                    toggleSemanticLabel: l10n.toggleServiceSelection(s.title),
                    onToggleSelect: () => onToggleService(s),
                    onTap: () => context.push('/services/${s.id}', extra: s),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _JobBagBar extends StatelessWidget {
  final List<ServiceModel> services;
  final bool isOffline;
  final VoidCallback onReview;
  final VoidCallback onClear;
  final VoidCallback onBook;

  const _JobBagBar({
    required this.services,
    required this.isOffline,
    required this.onReview,
    required this.onClear,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final totalPrice = services.fold<double>(0, (sum, s) => sum + s.price);
    final totalMins = services.fold<int>(0, (sum, s) => sum + s.durationMins);

    return Material(
      color: jc.raisedSurface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: jc.hairline, width: 1.5)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onReview,
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: jc.orangeTint,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: jc.orange, width: 1.2),
                          ),
                          child: Icon(Icons.shopping_bag_outlined, color: jc.orange, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      l10n.selectedServicesCount(services.length),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: jc.ink,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(Icons.expand_less_rounded, size: 18, color: jc.muted),
                                ],
                              ),
                              const SizedBox(height: 1),
                              Text(
                                '${Formatters.rupee(totalPrice)} · ${Formatters.duration(totalMins)} · ${l10n.reviewBagHint}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.mono(
                                  context,
                                  fontSize: 11,
                                  color: jc.orange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: onClear,
                tooltip: l10n.clearBag,
                icon: Icon(Icons.close_rounded, color: jc.muted),
              ),
              const SizedBox(width: 4),
              FilledButton(
                onPressed: isOffline ? null : onBook,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
                child: Text(l10n.bookSelectedCta(services.length)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JobBagReviewSheet extends ConsumerWidget {
  final bool isOffline;
  final ValueChanged<List<ServiceModel>> onProceedToBook;

  const _JobBagReviewSheet({
    required this.isOffline,
    required this.onProceedToBook,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final services = ref.watch(jobBagProvider);
    final totalPrice = services.fold<double>(0, (sum, s) => sum + s.price);
    final totalMins = services.fold<int>(0, (sum, s) => sum + s.durationMins);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: jc.hairline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.jobBagTitle,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.bundleSummaryCount(
                        services.length,
                        Formatters.duration(totalMins).toUpperCase(),
                      ),
                      style: AppTheme.mono(context, fontSize: 11.5, color: jc.muted),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: services.isEmpty
                    ? null
                    : () {
                        ref.read(jobBagProvider.notifier).clear();
                        Navigator.of(context).pop();
                      },
                child: Text(l10n.clearBag),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: services.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final s = services[index];
                return Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
                  decoration: BoxDecoration(
                    color: jc.paperObject,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: jc.paperObjectBorder, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: jc.orangeTint,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(categoryIcon(s.category), color: jc.orange, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: jc.onPaperObject,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${s.category.toUpperCase()} · ${Formatters.duration(s.durationMins).toUpperCase()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.mono(
                                context,
                                fontSize: 10.5,
                                color: jc.onPaperObjectMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        Formatters.rupee(s.price),
                        style: AppTheme.mono(
                          context,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: jc.orange,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.removeService(s.title),
                        onPressed: () {
                          ref.read(jobBagProvider.notifier).remove(s.id);
                          if (services.length <= 1) {
                            Navigator.of(context).pop();
                          }
                        },
                        icon: Icon(Icons.delete_outline_rounded, color: jc.stampRed, size: 20),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                l10n.totalLabel,
                style: AppTheme.mono(context, fontSize: 12, color: jc.muted),
              ),
              const Spacer(),
              Text(
                '${Formatters.rupee(totalPrice)} · ${Formatters.duration(totalMins)}',
                style: AppTheme.mono(
                  context,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: jc.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: (isOffline || services.isEmpty) ? null : () => onProceedToBook(services),
            child: Text(l10n.pickDateAndSlot),
          ),
        ],
      ),
    );
  }
}
