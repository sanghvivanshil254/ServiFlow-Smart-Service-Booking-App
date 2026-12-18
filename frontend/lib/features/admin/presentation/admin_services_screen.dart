import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/utils/validators.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/admin/data/admin_repository.dart';
import 'package:serviflow/features/admin/presentation/admin_providers.dart';
import 'package:serviflow/features/services/data/service_models.dart';
import 'package:serviflow/features/services/presentation/services_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class AdminServicesScreen extends ConsumerWidget {
  const AdminServicesScreen({super.key});

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    ServiceModel? existing,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _ServiceFormDialog(existing: existing),
    );
    if (saved == true) {
      ref.invalidate(adminServicesProvider);
      ref.invalidate(servicesListProvider);
      ref.invalidate(categoriesProvider);
    }
  }

  Future<void> _softDelete(
    BuildContext context,
    WidgetRef ref,
    ServiceModel service,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteService),
        content: Text('Deactivate "${service.title}"? Past bookings remain intact.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.keepBooking),
          ),
          FilledButton(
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
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final servicesAsync = ref.watch(adminServicesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.manageServicesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.addService),
      ),
      body: servicesAsync.when(
        loading: () => const SkeletonListView(),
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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
              itemCount: services.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final s = services[index];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                      child: Icon(categoryIcon(s.category), color: AppColors.primary),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (!s.isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.statusCancelled.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              l10n.inactiveBadge,
                              style: const TextStyle(
                                color: AppColors.statusCancelled,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Text(
                      '${s.category} · ${Formatters.rupee(s.price)} · ${Formatters.duration(s.durationMins)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _openForm(context, ref, existing: s),
                        ),
                        if (s.isActive)
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.statusCancelled),
                            onPressed: () => _softDelete(context, ref, s),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _ServiceFormDialog extends ConsumerStatefulWidget {
  final ServiceModel? existing;

  const _ServiceFormDialog({this.existing});

  @override
  ConsumerState<_ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends ConsumerState<_ServiceFormDialog> {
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEdit = widget.existing != null;
    return AlertDialog(
      title: Text(isEdit ? l10n.editService : l10n.addService),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) => Validators.requiredField(v, label: 'Title'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _categoryCtrl,
                  decoration: const InputDecoration(labelText: 'Category'),
                  validator: (v) => Validators.requiredField(v, label: 'Category'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price (INR)'),
                  validator: (v) => Validators.positiveNumber(v, label: 'Price'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _durationCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Duration (mins)'),
                  validator: (v) => Validators.positiveInt(v, label: 'Duration'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _imageCtrl,
                  decoration: const InputDecoration(labelText: 'Image URL'),
                  validator: (v) => Validators.requiredField(v, label: 'Image URL'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Description must be at least 5 characters'
                      : null,
                ),
                if (isEdit)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Active'),
                    value: _isActive,
                    onChanged: (val) => setState(() => _isActive = val),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.keepBooking),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(l10n.saveProfileButton),
        ),
      ],
    );
  }
}
