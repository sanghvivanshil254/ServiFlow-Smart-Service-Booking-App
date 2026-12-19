import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/jobcard/paper_skeleton.dart';
import 'package:serviflow/core/widgets/jobcard/price_sticker.dart';
import 'package:serviflow/core/widgets/jobcard/work_lamp_background.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/booking/presentation/job_bag_provider.dart';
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
    final jc = context.jobColors;
    final detailAsync = ref.watch(serviceDetailProvider(serviceId));
    final service = detailAsync.valueOrNull?.data ?? initialService;

    if (service == null) {
      return Scaffold(
        appBar: AppBar(),
        body: WorkLampBackground(
          child: detailAsync.when(
            loading: () => const PaperSkeleton(count: 3, height: 104),
            error: (err, _) => ErrorStateView(
              message: err.toString(),
              onRetry: () => ref.invalidate(serviceDetailProvider(serviceId)),
            ),
            data: (res) => _ServiceDetailBody(service: res.data, isOffline: res.fromCache),
          ),
        ),
      );
    }

    final isOffline = detailAsync.valueOrNull?.fromCache ?? false;
    final bag = ref.watch(jobBagProvider);
    final inBag = bag.any((s) => s.id == service.id);
    final useBagCheckout = inBag && bag.length > 1;

    return Scaffold(
      appBar: AppBar(title: Text(service.category)),
      body: WorkLampBackground(
        child: _ServiceDetailBody(
          service: service,
          isOffline: isOffline,
        ),
      ),
      bottomNavigationBar: Material(
        color: jc.raisedSurface,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: jc.hairline, width: 1.2)),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => ref.read(jobBagProvider.notifier).toggle(service),
                      icon: Icon(
                        inBag ? Icons.check_rounded : Icons.add_rounded,
                        size: 18,
                      ),
                      label: Text(
                        inBag ? l10n.addedToBag : l10n.addToBag,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: isOffline
                          ? null
                          : () {
                              if (useBagCheckout) {
                                context.push('/book-bundle', extra: bag);
                              } else {
                                context.push('/book/${service.id}', extra: service);
                              }
                            },
                      child: Text(
                        useBagCheckout ? l10n.bookSelectedCta(bag.length) : l10n.bookNow,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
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
    final jc = context.jobColors;
    final l10n = AppLocalizations.of(context)!;
    final priceText = Formatters.rupee(service.price);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        if (isOffline) ...[
          const OfflineBanner(),
          const SizedBox(height: 12),
        ],
        // Tag-style hero card with punched corner hole + PriceSticker
        Container(
          decoration: BoxDecoration(
            color: jc.paperObject,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: jc.paperObjectBorder, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              SizedBox(
                height: 220,
                width: double.infinity,
                child: CachedNetworkImage(
                  imageUrl: service.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                    color: jc.orangeTint,
                    child: Icon(
                      categoryIcon(service.category),
                      size: 64,
                      color: jc.orange,
                    ),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: jc.orangeTint,
                    child: Icon(
                      categoryIcon(service.category),
                      size: 64,
                      color: jc.orange,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: jc.paper,
                    shape: BoxShape.circle,
                    border: Border.all(color: jc.paperObjectBorder, width: 1.5),
                  ),
                ),
              ),
              Positioned(
                right: 14,
                bottom: 14,
                child: PriceSticker(priceText: priceText),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          service.title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 16),
        // Spec sheet card (TRADE, DURATION, RATE)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: jc.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: jc.cardBorder, width: 1.5),
          ),
          child: Column(
            children: [
              _SpecRow(
                label: l10n.specTrade,
                value: service.category,
                icon: categoryIcon(service.category),
              ),
              Divider(height: 20, color: jc.hairline),
              _SpecRow(
                label: l10n.specDuration,
                value: Formatters.duration(service.durationMins),
                icon: Icons.schedule_rounded,
              ),
              Divider(height: 20, color: jc.hairline),
              _SpecRow(
                label: l10n.specRate,
                value: priceText,
                icon: Icons.sell_outlined,
                highlightValue: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Job description paper card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: jc.paperObject,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: jc.paperObjectBorder, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.aboutThisJob,
                style: AppTheme.mono(
                  context,
                  fontSize: 11,
                  color: jc.onPaperObjectMuted,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                service.description,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: jc.onPaperObject,
                      height: 1.45,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool highlightValue;

  const _SpecRow({
    required this.label,
    required this.value,
    required this.icon,
    this.highlightValue = false,
  });

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    return Row(
      children: [
        Icon(icon, size: 18, color: jc.orange),
        const SizedBox(width: 10),
        Text(
          label,
          style: AppTheme.mono(
            context,
            fontSize: 11.5,
            color: jc.muted,
            letterSpacing: 0.9,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTheme.mono(
              context,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: highlightValue ? jc.orange : jc.ink,
            ),
          ),
        ),
      ],
    );
  }
}
