import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:serviflow/core/theme/app_theme.dart';

/// A yellow tape-measure horizontal date picker with painted ruler ticks and day snapping.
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
  bool _isSnapping = false;

  @override
  void initState() {
    super.initState();
    final idx = _selectedIndex();
    _scrollController = ScrollController(initialScrollOffset: idx * _itemWidth * 0.5);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
    final monthLabel = DateFormat('MMM yyyy').format(widget.selectedDate).toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          monthLabel,
          style: AppTheme.mono(
            context,
            fontSize: 12,
            color: jc.muted,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: 'Date ruler for $monthLabel',
          child: Container(
            height: 78,
            decoration: BoxDecoration(
              color: jc.tapeYellow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: jc.cardBorder, width: 1.5),
            ),
            clipBehavior: Clip.antiAlias,
            child: NotificationListener<ScrollEndNotification>(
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
                  final dayNum = DateFormat('dd').format(day);
                  final dayName = DateFormat('EEE').format(day).toUpperCase();

                  return Semantics(
                    button: true,
                    selected: isSelected,
                    label: DateFormat('EEEE d MMMM').format(day),
                    child: InkWell(
                      onTap: () => _selectDay(day),
                      child: CustomPaint(
                        painter: _RulerTickPainter(lineColor: AppColors.ink),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected ? jc.orange : Colors.transparent,
                                shape: BoxShape.circle,
                                border: isSelected
                                    ? Border.all(color: AppColors.ink, width: 1.5)
                                    : null,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    dayNum,
                                    style: AppTheme.mono(
                                      context,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected ? Colors.white : AppColors.ink,
                                    ),
                                  ),
                                  Text(
                                    dayName,
                                    style: AppTheme.mono(
                                      context,
                                      fontSize: 9,
                                      color: isSelected
                                          ? Colors.white.withValues(alpha: 0.9)
                                          : AppColors.ink.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RulerTickPainter extends CustomPainter {
  final Color lineColor;

  _RulerTickPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor.withValues(alpha: 0.65)
      ..strokeWidth = 1.4;

    final centerX = size.width / 2;
    canvas.drawLine(Offset(centerX, 0), Offset(centerX, 14), paint);
    for (var i = 1; i <= 3; i++) {
      final offset = i * (size.width / 8);
      if (centerX - offset >= 4) {
        canvas.drawLine(Offset(centerX - offset, 0), Offset(centerX - offset, 8), paint);
      }
      if (centerX + offset <= size.width - 4) {
        canvas.drawLine(Offset(centerX + offset, 0), Offset(centerX + offset, 8), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RulerTickPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}
