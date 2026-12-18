import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/network/dio_client.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/utils/validators.dart';
import 'package:serviflow/core/widgets/jobcard/paper_skeleton.dart';
import 'package:serviflow/core/widgets/jobcard/work_lamp_background.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/admin/data/admin_repository.dart';
import 'package:serviflow/features/admin/presentation/admin_providers.dart';
import 'package:serviflow/features/services/data/service_models.dart';
import 'package:serviflow/features/services/presentation/services_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class AdminServicesScreen extends ConsumerStatefulWidget {
  const AdminServicesScreen({super.key});

  @override
  ConsumerState<AdminServicesScreen> createState() => _AdminServicesScreenState();
}

class _AdminServicesScreenState extends ConsumerState<AdminServicesScreen> {
  final Map<String, bool> _optimisticActive = {};
  final Set<String> _togglingIds = {};

  Future<void> _openForm(ServiceModel? existing) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ServiceFormSheet(existing: existing),
    );
    if (saved == true) {
      ref.invalidate(adminServicesProvider);
      ref.invalidate(servicesListProvider);
      ref.invalidate(categoriesProvider);
    }
  }

  Future<void> _toggleShelf(ServiceModel service, bool nextActive) async {
    if (_togglingIds.contains(service.id)) return;
    setState(() {
      _togglingIds.add(service.id);
      _optimisticActive[service.id] = nextActive;
    });
    try {
      await ref.read(adminRepositoryProvider).updateService(
            id: service.id,
            title: service.title,
            category: service.category,
            description: service.description,
            price: service.price,
            durationMins: service.durationMins,
            imageUrl: service.imageUrl,
            isActive: nextActive,
          );
      _optimisticActive.remove(service.id);
      ref.invalidate(adminServicesProvider);
      ref.invalidate(servicesListProvider);
      ref.invalidate(categoriesProvider);
    } catch (e) {
      if (mounted) {
        setState(() => _optimisticActive.remove(service.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(unwrapDioError(e).message)),
        );
      }
    } finally {
      if (mounted) setState(() => _togglingIds.remove(service.id));
    }
  }

  Future<void> _softDelete(ServiceModel service) async {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteService),
        content: Text(l10n.deactivateConfirmBody(service.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.keepBooking),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: jc.stampRed,
              foregroundColor: jc.onOrange,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.deleteService),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(adminRepositoryProvider).softDeleteService(service.id);
      ref.invalidate(adminServicesProvider);
      ref.invalidate(servicesListProvider);
      ref.invalidate(categoriesProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(unwrapDioError(e).message)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final servicesAsync = ref.watch(adminServicesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.manageServicesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: jc.orange,
        foregroundColor: jc.onOrange,
        onPressed: () => _openForm(null),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addService),
      ),
      body: WorkLampBackground(
        child: servicesAsync.when(
          loading: () => const PaperSkeleton(),
          error: (err, _) => ErrorStateView(
            message: err.toString(),
            onRetry: () => ref.invalidate(adminServicesProvider),
          ),
          data: (services) {
            if (services.isEmpty) {
              return EmptyStateView(
                icon: Icons.home_repair_service_outlined,
                message: l10n.emptyServices,
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(adminServicesProvider);
                await ref.read(adminServicesProvider.future);
              },
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 108),
                itemCount: services.length + 1,
                separatorBuilder: (_, idx) => SizedBox(height: idx == 0 ? 12 : 10),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Text(
                      l10n.rateCardSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: jc.muted),
                    );
                  }
                  final s = services[index - 1];
                  final isActive = _optimisticActive[s.id] ?? s.isActive;
                  final isToggling = _togglingIds.contains(s.id);

                  return Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                    decoration: BoxDecoration(
                      color: isActive ? jc.card : jc.paper,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isActive ? jc.cardBorder : jc.hairline,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                s.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: isActive ? jc.ink : jc.muted,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 28,
                              height: 12,
                              child: CustomPaint(
                                painter: _DottedLeaderPainter(color: jc.hairline),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              Formatters.rupee(s.price),
                              style: AppTheme.mono(
                                context,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: isActive ? jc.orange : jc.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${s.category.toUpperCase()} · ${Formatters.duration(s.durationMins).toUpperCase()}',
                                    style: AppTheme.mono(
                                      context,
                                      fontSize: 11,
                                      color: jc.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isActive ? l10n.onShelf : l10n.offShelf,
                                    style: AppTheme.mono(
                                      context,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: isActive ? jc.verifiedGreen : jc.stampRed,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: isActive,
                              onChanged: isToggling ? null : (val) => _toggleShelf(s, val),
                            ),
                            IconButton(
                              tooltip: l10n.editService,
                              icon: Icon(Icons.edit_outlined, color: jc.ink),
                              onPressed: () => _openForm(s),
                            ),
                            if (isActive)
                              IconButton(
                                tooltip: l10n.deleteService,
                                icon: Icon(Icons.delete_outline_rounded, color: jc.stampRed),
                                onPressed: () => _softDelete(s),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DottedLeaderPainter extends CustomPainter {
  final Color color;

  _DottedLeaderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final y = size.height / 2;
    for (double x = 2; x < size.width - 2; x += 6) {
      canvas.drawCircle(Offset(x, y), 1.1, p);
    }
  }

  @override
  bool shouldRepaint(covariant _DottedLeaderPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _ServiceFormSheet extends ConsumerStatefulWidget {
  final ServiceModel? existing;

  const _ServiceFormSheet({this.existing});

  @override
  ConsumerState<_ServiceFormSheet> createState() => _ServiceFormSheetState();
}

class _ServiceFormSheetState extends ConsumerState<_ServiceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _categoryCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _durationCtrl;
  late final TextEditingController _imageCtrl;
  late bool _isActive;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _categoryCtrl = TextEditingController(text: e?.category ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _priceCtrl = TextEditingController(text: e != null ? e.price.toStringAsFixed(0) : '');
    _durationCtrl = TextEditingController(text: e != null ? '${e.durationMins}' : '60');
    _imageCtrl = TextEditingController(
      text: e?.imageUrl ??
          'https://images.unsplash.com/photo-1581578731548-c6464f3cc3b6?auto=format&fit=crop&w=800&q=80',
    );
    _isActive = e?.isActive ?? true;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _categoryCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _durationCtrl.dispose();
    _imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(adminRepositoryProvider);
      if (widget.existing == null) {
        await repo.createService(
          title: _titleCtrl.text,
          category: _categoryCtrl.text,
          description: _descCtrl.text,
          price: double.parse(_priceCtrl.text.trim()),
          durationMins: int.parse(_durationCtrl.text.trim()),
          imageUrl: _imageCtrl.text,
        );
      } else {
        await repo.updateService(
          id: widget.existing!.id,
          title: _titleCtrl.text,
          category: _categoryCtrl.text,
          description: _descCtrl.text,
          price: double.parse(_priceCtrl.text.trim()),
          durationMins: int.parse(_durationCtrl.text.trim()),
          imageUrl: _imageCtrl.text,
          isActive: _isActive,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(unwrapDioError(e).message)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final isEdit = widget.existing != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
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
              const SizedBox(height: 14),
              Text(
                isEdit ? l10n.editService : l10n.addService,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleCtrl,
                decoration: InputDecoration(labelText: l10n.fieldTitle),
                validator: (v) =>
                    Validators.requiredField(v, label: l10n.fieldTitle, l10n: l10n),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _categoryCtrl,
                decoration: InputDecoration(labelText: l10n.fieldCategory),
                validator: (v) =>
                    Validators.requiredField(v, label: l10n.fieldCategory, l10n: l10n),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.fieldPriceInr),
                      validator: (v) => Validators.positiveNumber(
                        v,
                        label: l10n.fieldPriceInr,
                        l10n: l10n,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _durationCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.fieldDurationMins),
                      validator: (v) => Validators.positiveInt(
                        v,
                        label: l10n.fieldDurationMins,
                        l10n: l10n,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _imageCtrl,
                decoration: InputDecoration(labelText: l10n.fieldImageUrl),
                validator: (v) =>
                    Validators.requiredField(v, label: l10n.fieldImageUrl, l10n: l10n),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: InputDecoration(labelText: l10n.fieldDescription),
                validator: (v) =>
                    (v == null || v.trim().length < 5) ? l10n.valDescriptionMin : null,
              ),
              if (isEdit)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.onShelf),
                  value: _isActive,
                  onChanged: (val) => setState(() => _isActive = val),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                      child: Text(l10n.keepBooking),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving ? null : _submit,
                      child: _saving
                          ? SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: jc.onOrange,
                              ),
                            )
                          : Text(l10n.saveProfileButton),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
