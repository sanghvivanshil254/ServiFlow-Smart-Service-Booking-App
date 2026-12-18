import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';

/// A yellow tape-measure horizontal date picker with painted ruler ticks,
/// smooth ValueNotifier-backed scrubbing, and Gujarati/English formatting.
class TapeMeasureDateStrip extends StatefulWidget {
  final List<DateTime> days;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const TapeMeasureDateStrip({
    super.key,
    required this.days,
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  State<TapeMeasureDateStrip> createState() => _TapeMeasureDateStripState();
}

class _TapeMeasureDateStripState extends State<TapeMeasureDateStrip> {
  static const double _itemWidth = 64.0;
  late final ScrollController _scrollController;
  late final ValueNotifier<double> _scrollOffsetNotifier;
  late final ValueNotifier<DateTime> _visibleDateNotifier;
  bool _isSnapping = false;

  @override
  void initState() {
    super.initState();
    final idx = _selectedIndex();
    final initialOffset = idx * _itemWidth * 0.5;
    _scrollController = ScrollController(initialScrollOffset: initialOffset);
    _scrollOffsetNotifier = ValueNotifier<double>(initialOffset);
    _visibleDateNotifier = ValueNotifier<DateTime>(widget.selectedDate);
    _scrollController.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant TapeMeasureDateStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate) {
      _visibleDateNotifier.value = widget.selectedDate;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _scrollOffsetNotifier.dispose();
    _visibleDateNotifier.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients || widget.days.isEmpty) return;
    final offset = _scrollController.offset;
    _scrollOffsetNotifier.value = offset;
    final centerIdx = (offset / _itemWidth)
        .round()
        .clamp(0, widget.days.length - 1);
    final day = widget.days[centerIdx];
    final current = _visibleDateNotifier.value;
    if (day.month != current.month || day.year != current.year) {
      _visibleDateNotifier.value = day;
    }
  }

  int _selectedIndex() {
    final idx = widget.days.indexWhere(
      (d) =>
          d.year == widget.selectedDate.year &&
          d.month == widget.selectedDate.month &&
          d.day == widget.selectedDate.day,
    );
    return idx < 0 ? 0 : idx;
  }

  void _selectDay(DateTime day) {
    final current = widget.selectedDate;
    final changed =
        day.year != current.year || day.month != current.month || day.day != current.day;
    _visibleDateNotifier.value = day;
    if (changed) {
      HapticFeedback.selectionClick();
      widget.onDateSelected(day);
    }
  }

  void _snapToNearest() {
    if (_isSnapping || !_scrollController.hasClients || widget.days.isEmpty) return;
    final targetIdx = (_scrollController.offset / _itemWidth)
        .round()
        .clamp(0, widget.days.length - 1);
    final targetOffset = (targetIdx * _itemWidth)
        .clamp(0.0, _scrollController.position.maxScrollExtent);
    if ((_scrollController.offset - targetOffset).abs() > 2) {
      final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (reduceMotion) {
        _scrollController.jumpTo(targetOffset);
        return;
      }
      _isSnapping = true;
      _scrollController
          .animateTo(
            targetOffset,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
          )
          .whenComplete(() => _isSnapping = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    final locale = Localizations.localeOf(context).languageCode;
    final onSelectedPill = jc.onOrange;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ValueListenableBuilder<DateTime>(
          valueListenable: _visibleDateNotifier,
          builder: (context, visibleDay, _) {
            final label = Formatters.monthYearLabel(visibleDay, locale);
            return Text(
              label,
              style: AppTheme.mono(
                context,
                fontSize: 12,
                color: jc.muted,
                letterSpacing: 1.0,
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Semantics(
          label: Formatters.monthYearLabel(widget.selectedDate, locale),
          child: Container(
            height: 88,
            decoration: BoxDecoration(
              color: jc.tapeYellow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.ink, width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _RulerBackdropPainter(
                        scrollOffset: _scrollOffsetNotifier,
                        lineColor: AppColors.ink,
                        stepWidth: _itemWidth,
                      ),
                    ),
                  ),
                ),
                NotificationListener<ScrollEndNotification>(
                  onNotification: (_) {
                    _snapToNearest();
                    return false;
                  },
                  child: ListView.builder(
                    controller: _scrollController,
                    scrollDirection: Axis.horizontal,
                    itemExtent: _itemWidth,
                    itemCount: widget.days.length,
                    itemBuilder: (context, index) {
                      final day = widget.days[index];
                      final isSelected = day.year == widget.selectedDate.year &&
                          day.month == widget.selectedDate.month &&
                          day.day == widget.selectedDate.day;
                      final dayNum = DateFormat('dd', locale).format(day);
                      final dayName = DateFormat('EEE', locale).format(day).toUpperCase();

                      return Semantics(
                        button: true,
                        selected: isSelected,
                        label: DateFormat('EEEE d MMMM', locale).format(day),
                        child: InkWell(
                          onTap: () => _selectDay(day),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                width: 48,
                                height: 50,
                                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isSelected ? jc.orange : Colors.transparent,
                                  shape: BoxShape.circle,
                                  border: isSelected
                                      ? Border.all(color: AppColors.ink, width: 1.5)
                                      : null,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        dayNum,
                                        style: AppTheme.mono(
                                          context,
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w500,
                                          color: isSelected ? onSelectedPill : AppColors.ink,
                                        ),
                                      ),
                                      Text(
                                        dayName,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.mono(
                                          context,
                                          fontSize: 9,
                                          color: isSelected
                                              ? onSelectedPill.withValues(alpha: 0.92)
                                              : AppColors.ink.withValues(alpha: 0.78),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _RulerBackdropPainter extends CustomPainter {
  final ValueNotifier<double> scrollOffset;
  final Color lineColor;
  final double stepWidth;

  _RulerBackdropPainter({
    required this.scrollOffset,
    required this.lineColor,
    required this.stepWidth,
  }) : super(repaint: scrollOffset);

  @override
  void paint(Canvas canvas, Size size) {
    final majorPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.75)
      ..strokeWidth = 1.5;
    final minorPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.45)
      ..strokeWidth = 1.2;

    final offset = scrollOffset.value;
    final minorStep = stepWidth / 4;
    final start = -(offset % stepWidth) - stepWidth;
    for (double x = start; x <= size.width + stepWidth; x += stepWidth) {
      final center = x + stepWidth / 2;
      canvas.drawLine(Offset(center, 0), Offset(center, 15), majorPaint);
      for (var i = 1; i <= 3; i++) {
        final dx = minorStep * i;
        if (center - dx >= -4 && center - dx <= size.width + 4) {
          canvas.drawLine(Offset(center - dx, 0), Offset(center - dx, 8), minorPaint);
        }
        if (center + dx >= -4 && center + dx <= size.width + 4) {
          canvas.drawLine(Offset(center + dx, 0), Offset(center + dx, 8), minorPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RulerBackdropPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor ||
      oldDelegate.stepWidth != stepWidth ||
      oldDelegate.scrollOffset != scrollOffset;
}
