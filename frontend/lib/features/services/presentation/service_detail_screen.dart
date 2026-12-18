import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/services/data/service_models.dart';
import 'package:serviflow/features/services/presentation/services_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class ServiceDetailScreen extends ConsumerWidget {
  final String serviceId;
  final ServiceModel? initialService;

  const ServiceDetailScreen({
    super.key,
    required this.serviceId,
    this.initialService,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final detailAsync = ref.watch(serviceDetailProvider(serviceId));
    final service = detailAsync.valueOrNull?.data ?? initialService;

    if (service == null) {
      return Scaffold(
        appBar: AppBar(),
        body: detailAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => ErrorStateView(
            message: err.toString(),
            onRetry: () => ref.invalidate(serviceDetailProvider(serviceId)),
          ),
          data: (res) => _ServiceDetailBody(service: res.data, isOffline: res.fromCache),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(service.category)),
      body: _ServiceDetailBody(
        service: service,
        isOffline: detailAsync.valueOrNull?.fromCache ?? false,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
            onPressed: (detailAsync.valueOrNull?.fromCache ?? false)
                ? null
                : () => context.push('/book/${service.id}', extra: service),
            child: Text(
              l10n.bookNow,
              style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
    );
  }
}

class _ServiceDetailBody extends StatelessWidget {
  final ServiceModel service;
  final bool isOffline;

  const _ServiceDetailBody({required this.service, required this.isOffline});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (isOffline) const OfflineBanner(),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 220,
            width: double.infinity,
            child: CachedNetworkImage(
              imageUrl: service.imageUrl,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                color: AppColors.primary.withValues(alpha: 0.1),
                child: Icon(categoryIcon(service.category), size: 64, color: AppColors.primary),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Chip(label: Text(service.category)),
            const Spacer(),
            Text(
              Formatters.rupee(service.price),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          service.title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.schedule_rounded, size: 18, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(Formatters.duration(service.durationMins)),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              service.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
      ],
    );
  }
}
