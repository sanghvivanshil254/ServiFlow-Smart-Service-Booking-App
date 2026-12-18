import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:serviflow/core/network/dio_client.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/state_views.dart';
import 'package:serviflow/features/booking/data/booking_repository.dart';
import 'package:serviflow/features/booking/presentation/booking_provider.dart';
import 'package:serviflow/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:serviflow/features/services/data/service_models.dart';
import 'package:serviflow/features/services/presentation/services_provider.dart';
import 'package:serviflow/l10n/app_localizations.dart';

class BookServiceScreen extends ConsumerStatefulWidget {
  final String serviceId;
  final ServiceModel? initialService;

  const BookServiceScreen({
    super.key,
    required this.serviceId,
    this.initialService,
  });

  @override
  ConsumerState<BookServiceScreen> createState() => _BookServiceScreenState();
}

class _BookServiceScreenState extends ConsumerState<BookServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  late final List<DateTime> _days;
  late DateTime _selectedDate;
  String? _selectedSlot;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _days = List.generate(14, (i) => DateTime(today.year, today.month, today.day + i));
    _selectedDate = _days.first;
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirm(ServiceModel service) async {
    if (_selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.selectTimeSlot)),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final dateStr = Formatters.apiDate(_selectedDate);
    setState(() => _submitting = true);
    try {
      await ref.read(bookingRepositoryProvider).createBooking(
            serviceId: service.id,
            bookingDate: dateStr,
            timeSlot: _selectedSlot!,
            address: _addressCtrl.text,
            notes: _notesCtrl.text,
          );
      ref.invalidate(myBookingsProvider);
      if (mounted) {
        context.go('/booking-confirmed');
      }
    } catch (e) {
      final err = unwrapDioError(e);
      if (err.statusCode == 409) {
        ref.invalidate(slotsProvider((serviceId: widget.serviceId, date: dateStr)));
        if (mounted) {
          setState(() => _selectedSlot = null);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.slotTakenError)),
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
    final serviceAsync = ref.watch(serviceDetailProvider(widget.serviceId));
    final service = serviceAsync.valueOrNull?.data ?? widget.initialService;
    final dateStr = Formatters.apiDate(_selectedDate);
    final slotsAsync = ref.watch(slotsProvider((serviceId: widget.serviceId, date: dateStr)));

    if (service == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.confirmBooking)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(service.title)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l10n.selectDate,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _days.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final day = _days[index];
                  final isSelected = Formatters.apiDate(day) == dateStr;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      setState(() {
                        _selectedDate = day;
                        _selectedSlot = null;
                      });
                    },
                    child: Container(
                      width: 68,
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : Theme.of(context).dividerColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            Formatters.shortDayLabel(day),
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected ? Colors.white70 : null,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Formatters.shortDateLabel(day),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: isSelected ? Colors.white : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.selectTimeSlot,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            slotsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => ErrorStateView(
                message: err.toString(),
                onRetry: () => ref.invalidate(
                  slotsProvider((serviceId: widget.serviceId, date: dateStr)),
                ),
              ),
              data: (slots) => SlotGrid(
                slots: slots,
                selectedSlot: _selectedSlot,
                onSelect: (slot) => setState(() => _selectedSlot = slot),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _addressCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l10n.addressLabel,
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
              validator: (v) {
                if (v == null || v.trim().length < 5) {
                  return 'Enter a complete service address (min 5 characters)';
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
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.title,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                    const SizedBox(height: 6),
                    Text('${Formatters.displayDate(dateStr)} · ${_selectedSlot ?? "-"}'),
                    const SizedBox(height: 6),
                    Text(
                      Formatters.rupee(service.price),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _submitting ? null : () => _confirm(service),
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(l10n.confirmBooking),
            ),
          ],
        ),
      ),
    );
  }
}
