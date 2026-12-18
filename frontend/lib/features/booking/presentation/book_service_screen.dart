import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviflow/core/network/dio_client.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/jobcard/paper_skeleton.dart';
import 'package:serviflow/core/widgets/jobcard/price_sticker.dart';
import 'package:serviflow/core/widgets/jobcard/tape_measure_date_strip.dart';
import 'package:serviflow/core/widgets/jobcard/work_lamp_background.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/booking/data/booking_repository.dart';
import 'package:serviflow/features/booking/presentation/booking_provider.dart';
import 'package:serviflow/features/booking/presentation/job_bag_provider.dart';
import 'package:serviflow/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:serviflow/features/services/data/service_models.dart';
import 'package:serviflow/features/services/presentation/services_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class BookServiceScreen extends ConsumerStatefulWidget {
  final String serviceId;
  final ServiceModel? initialService;
  final List<ServiceModel>? initialServices;

  const BookServiceScreen({
    super.key,
    required this.serviceId,
    this.initialService,
    this.initialServices,
  });

  @override
  ConsumerState<BookServiceScreen> createState() => _BookServiceScreenState();
}

class _BookServiceScreenState extends ConsumerState<BookServiceScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  late final List<DateTime> _days;
  late DateTime _selectedDate;
  late final AnimationController _shakeCtrl;
  late List<ServiceModel> _bundleServices;
  String? _selectedSlot;
  String? _slotTakenBanner;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _bundleServices = widget.initialServices != null && widget.initialServices!.isNotEmpty
        ? List<ServiceModel>.of(widget.initialServices!)
        : <ServiceModel>[];
    final today = Formatters.istToday();
    _days = List.generate(14, (i) => DateTime(today.year, today.month, today.day + i));
    _selectedDate = _days.first;
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void dispose() {
    _shakeCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _triggerSlotShake() {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      HapticFeedback.selectionClick();
      return;
    }
    HapticFeedback.heavyImpact();
    _shakeCtrl.forward(from: 0);
  }

  String get _slotsServiceKey {
    if (_bundleServices.isNotEmpty) {
      return _bundleServices.map((s) => s.id).join(',');
    }
    return widget.serviceId;
  }

  void _removeBundledService(ServiceModel service) {
    if (_bundleServices.length <= 1) return;
    final dateStr = Formatters.apiDate(_selectedDate);
    setState(() {
      _bundleServices.removeWhere((s) => s.id == service.id);
      _selectedSlot = null;
      _slotTakenBanner = null;
    });
    ref.read(jobBagProvider.notifier).remove(service.id);
    ref.invalidate(slotsProvider((serviceId: _slotsServiceKey, date: dateStr)));
  }

  void _onDateChanged(DateTime day) {
    final dateStr = Formatters.apiDate(day);
    setState(() {
      _selectedDate = day;
      _selectedSlot = null;
      _slotTakenBanner = null;
    });
    ref.invalidate(slotsProvider((serviceId: _slotsServiceKey, date: dateStr)));
  }

  Future<void> _confirm(List<ServiceModel> services) async {
    final l10n = AppLocalizations.of(context)!;
    if (_selectedSlot == null) {
      _triggerSlotShake();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.selectSlotFirst)),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final dateStr = Formatters.apiDate(_selectedDate);
    final serviceIds = services.map((s) => s.id).toList();
    setState(() {
      _submitting = true;
      _slotTakenBanner = null;
    });
    try {
      final repo = ref.read(bookingRepositoryProvider);
      if (serviceIds.length > 1) {
        final createdList = await repo.createBatchBookings(
          serviceIds: serviceIds,
          bookingDate: dateStr,
          timeSlot: _selectedSlot!,
          address: _addressCtrl.text,
          notes: _notesCtrl.text,
        );
        for (final s in services) {
          ref.read(jobBagProvider.notifier).remove(s.id);
        }
        ref.invalidate(myBookingsProvider);
        if (mounted) {
          context.go('/booking-confirmed', extra: createdList);
        }
      } else {
        final created = await repo.createBooking(
          serviceId: serviceIds.first,
          bookingDate: dateStr,
          timeSlot: _selectedSlot!,
          address: _addressCtrl.text,
          notes: _notesCtrl.text,
        );
        ref.read(jobBagProvider.notifier).remove(serviceIds.first);
        ref.invalidate(myBookingsProvider);
        if (mounted) {
          context.go('/booking-confirmed', extra: created);
        }
      }
    } catch (e) {
      final err = unwrapDioError(e);
      if (err.statusCode == 409) {
        ref.invalidate(slotsProvider((serviceId: _slotsServiceKey, date: dateStr)));
        if (mounted) {
          final msg = AppLocalizations.of(context)!.slotTakenError;
          setState(() {
            _selectedSlot = null;
            _slotTakenBanner = msg;
          });
          _triggerSlotShake();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg)),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final locale = Localizations.localeOf(context).languageCode;
    final isBundle = _bundleServices.length > 1;
    final serviceAsync =
        _bundleServices.isNotEmpty ? null : ref.watch(serviceDetailProvider(widget.serviceId));
    final singleService = serviceAsync?.valueOrNull?.data ?? widget.initialService;
    final services = _bundleServices.isNotEmpty
        ? _bundleServices
        : (singleService != null ? [singleService] : const <ServiceModel>[]);
    final dateStr = Formatters.apiDate(_selectedDate);
    final slotsKey = _slotsServiceKey;
    final slotsAsync = ref.watch(slotsProvider((serviceId: slotsKey, date: dateStr)));

    if (services.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.confirmBooking)),
        body: const WorkLampBackground(child: SkeletonListView(count: 3)),
      );
    }

    final totalPrice = services.fold<double>(0, (sum, s) => sum + s.price);
    final totalDuration = services.fold<int>(0, (sum, s) => sum + s.durationMins);
    final ctaLabel = _selectedSlot != null
        ? l10n.lockSlotCta(
            Formatters.shortDateLabel(_selectedDate, locale),
            _selectedSlot!,
          )
        : l10n.selectSlotButtonHint;

    return Scaffold(
      appBar: AppBar(
        title: Text(isBundle ? l10n.selectedServicesCount(services.length) : services.first.title),
      ),
      body: WorkLampBackground(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Text(
                l10n.whenProCome,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 14),
              TapeMeasureDateStrip(
                days: _days,
                selectedDate: _selectedDate,
                onDateSelected: _onDateChanged,
              ),
              const SizedBox(height: 20),
              AnimatedBuilder(
                animation: _shakeCtrl,
                builder: (context, child) {
                  final dx = _shakeCtrl.isAnimating
                      ? math.sin(_shakeCtrl.value * math.pi * 6) *
                          9 *
                          (1 - _shakeCtrl.value)
                      : 0.0;
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: child,
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_slotTakenBanner != null) ...[
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: jc.stampRed.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: jc.stampRed, width: 1.5),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: jc.stampRed,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _slotTakenBanner!,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: jc.stampRed,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    slotsAsync.when(
                      loading: () => const SizedBox(
                        height: 196,
                        child: PaperSkeleton(count: 2, height: 76),
                      ),
                      error: (err, _) => ErrorStateView(
                        message: err.toString(),
                        onRetry: () => ref.invalidate(
                          slotsProvider((serviceId: slotsKey, date: dateStr)),
                        ),
                      ),
                      data: (slots) => SlotGrid(
                        slots: slots,
                        selectedSlot: _selectedSlot,
                        onSelect: (slot) => setState(() {
                          _selectedSlot = slot;
                          _slotTakenBanner = null;
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.whereProCome,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _addressCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.addressLabel,
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 5) {
                    return l10n.valAddressMin;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.notesLabel,
                  prefixIcon: const Icon(Icons.note_alt_outlined),
                ),
              ),
              const SizedBox(height: 20),
              // Compact job summary card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: jc.paperObject,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: jc.paperObjectBorder, width: 1.5),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isBundle
                                ? l10n.bundleSummaryCount(
                                    services.length,
                                    Formatters.duration(totalDuration).toUpperCase(),
                                  )
                                : l10n.bookingSummaryLabel,
                            style: AppTheme.mono(
                              context,
                              fontSize: 10.5,
                              color: jc.onPaperObjectMuted,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (!isBundle)
                            Text(
                              services.first.title,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: jc.onPaperObject,
                                  ),
                            )
                          else
                            ...services.map(
                              (s) => Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '• ${s.title} (${Formatters.rupee(s.price)})',
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: jc.onPaperObject,
                                            ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _removeBundledService(s),
                                      tooltip: l10n.removeService(s.title),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                      icon: Icon(
                                        Icons.close_rounded,
                                        size: 18,
                                        color: jc.stampRed,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            '${Formatters.displayDate(dateStr, locale)} · ${_selectedSlot ?? '-'}',
                            style: AppTheme.mono(
                              context,
                              fontSize: 12,
                              color: jc.onPaperObjectMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    PriceSticker(priceText: Formatters.rupee(totalPrice)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitting ? null : () => _confirm(services),
                child: _submitting
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: jc.paper,
                        ),
                      )
                    : Text(ctaLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
