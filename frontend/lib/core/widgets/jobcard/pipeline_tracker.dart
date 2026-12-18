import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/core/utils/formatters.dart';
import 'package:serviflow/core/widgets/jobcard/ink_stamp.dart';
import 'package:serviflow/features/booking/data/booking_models.dart';
import 'package:serviflow/l10n/app_localizations.dart';

enum PipelineStepState { completed, current, future, terminalError }

class PipelineStepData {
  final String title;
  final String subtitle;
  final PipelineStepState state;

  const PipelineStepData({
    required this.title,
    required this.subtitle,
    required this.state,
  });
}

/// Derives the pipeline nodes for a booking, including IST client-side "Scheduled" detection.
List<PipelineStepData> computePipelineStages(
  BookingModel booking,
  AppLocalizations l10n, {
  DateTime? nowUtc,
}) {
  final status = booking.status.toLowerCase();
  final requestedIst = booking.createdAt.toUtc().add(const Duration(hours: 5, minutes: 30));
  final requestedTime = DateFormat('h:mm a').format(requestedIst);
  final slotText = '${Formatters.displayDate(booking.bookingDate)} · ${booking.timeSlot}';

  if (status == 'rejected' || status == 'cancelled') {
    final terminalLabel = status == 'rejected' ? l10n.statusRejected : l10n.statusCancelled;
    return [
      PipelineStepData(
        title: l10n.stageRequested,
        subtitle: requestedTime,
        state: PipelineStepState.completed,
      ),
      PipelineStepData(
        title: terminalLabel,
        subtitle: slotText,
        state: PipelineStepState.terminalError,
      ),
    ];
  }

  if (status == 'pending') {
    return [
      PipelineStepData(
        title: l10n.stageRequested,
        subtitle: requestedTime,
        state: PipelineStepState.completed,
      ),
      PipelineStepData(
        title: l10n.stageDispatcherApproved,
        subtitle: l10n.dispatcherReviewing,
        state: PipelineStepState.current,
      ),
      PipelineStepData(
        title: l10n.stageScheduled,
        subtitle: slotText,
        state: PipelineStepState.future,
      ),
      PipelineStepData(
        title: l10n.stageFixed,
        subtitle: l10n.stageRateYourPro,
        state: PipelineStepState.future,
      ),
    ];
  }

  if (status == 'approved') {
    final isScheduledFuture = _isBookingSlotFutureIst(booking, nowUtc);
    return [
      PipelineStepData(
        title: l10n.stageRequested,
        subtitle: requestedTime,
        state: PipelineStepState.completed,
      ),
      PipelineStepData(
        title: l10n.stageDispatcherApproved,
        subtitle: l10n.statusApproved,
        state: PipelineStepState.completed,
      ),
      PipelineStepData(
        title: l10n.stageScheduled,
        subtitle: slotText,
        state: isScheduledFuture ? PipelineStepState.current : PipelineStepState.completed,
      ),
      PipelineStepData(
        title: l10n.stageFixed,
        subtitle: l10n.stageRateYourPro,
        state: isScheduledFuture ? PipelineStepState.future : PipelineStepState.current,
      ),
    ];
  }

  // completed
  return [
    PipelineStepData(
      title: l10n.stageRequested,
      subtitle: requestedTime,
      state: PipelineStepState.completed,
    ),
    PipelineStepData(
      title: l10n.stageDispatcherApproved,
      subtitle: l10n.statusApproved,
      state: PipelineStepState.completed,
    ),
    PipelineStepData(
      title: l10n.stageScheduled,
      subtitle: slotText,
      state: PipelineStepState.completed,
    ),
    PipelineStepData(
      title: l10n.stageFixed,
      subtitle: l10n.statusCompleted,
      state: PipelineStepState.completed,
    ),
  ];
}

bool _isBookingSlotFutureIst(BookingModel booking, DateTime? nowUtc) {
  try {
    final nowIst = nowUtc != null
        ? nowUtc.add(const Duration(hours: 5, minutes: 30))
        : Formatters.istNow();
    final todayIst = nowUtc != null
        ? DateTime(nowIst.year, nowIst.month, nowIst.day)
        : Formatters.istToday();
    final day = DateFormat('yyyy-MM-dd').parseStrict(booking.bookingDate);
    final bookingDay = DateTime(day.year, day.month, day.day);
    if (bookingDay.isBefore(todayIst)) return false;
    if (bookingDay.isAfter(todayIst)) return true;
    final slotTime = DateFormat('hh:mm a').parseStrict(booking.timeSlot);
    final slotIst = DateTime(day.year, day.month, day.day, slotTime.hour, slotTime.minute);
    final currentIstWall = DateTime(
      nowIst.year,
      nowIst.month,
      nowIst.day,
      nowIst.hour,
      nowIst.minute,
    );
    return slotIst.isAfter(currentIstWall);
  } catch (_) {
    return true;
  }
}

/// Vertical pipe tracker visualizing the 4 job lifecycle stages (or terminal rejection/cancellation).
class PipelineTracker extends StatefulWidget {
  final BookingModel booking;
  final DateTime? nowUtc;

  const PipelineTracker({
    super.key,
    required this.booking,
    this.nowUtc,
  });

  @override
  State<PipelineTracker> createState() => _PipelineTrackerState();
}

class _PipelineTrackerState extends State<PipelineTracker> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _pulseCtrl.stop();
      _pulseCtrl.value = 0.5;
    } else if (!_pulseCtrl.isAnimating) {
      _pulseCtrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final steps = computePipelineStages(widget.booking, l10n, nowUtc: widget.nowUtc);

    return Semantics(
      label: l10n.pipelineTitle,
      child: Column(
        children: List.generate(steps.length, (i) {
          final step = steps[i];
          final hasNext = i < steps.length - 1;
          final nextIsCompleted = hasNext && steps[i + 1].state == PipelineStepState.completed;
          final lineColor = (step.state == PipelineStepState.completed &&
                  (nextIsCompleted || (hasNext && steps[i + 1].state == PipelineStepState.current)))
              ? jc.verifiedGreen
              : jc.hairline;

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 36,
                  child: Column(
                    children: [
                      _PipelineNode(
                        state: step.state,
                        pulse: _pulseCtrl,
                      ),
                      if (hasNext)
                        Expanded(
                          child: CustomPaint(
                            painter: _PipeSegmentPainter(
                              color: lineColor,
                              dashed: lineColor == jc.hairline,
                            ),
                            child: const SizedBox(width: 4, height: 28),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: hasNext ? 22 : 4),
                    child: step.state == PipelineStepState.terminalError
                        ? Row(
                            children: [
                              InkStamp(
                                label: step.title,
                                color: jc.stampRed,
                                fontSize: 12,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  step.subtitle,
                                  style: AppTheme.mono(context, fontSize: 11, color: jc.muted),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: step.state == PipelineStepState.future
                                          ? jc.muted
                                          : jc.ink,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                step.subtitle,
                                style: AppTheme.mono(context, fontSize: 11.5, color: jc.muted),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _PipelineNode extends StatelessWidget {
  final PipelineStepState state;
  final Animation<double> pulse;

  const _PipelineNode({required this.state, required this.pulse});

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    switch (state) {
      case PipelineStepState.completed:
        return Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: jc.verifiedGreen, shape: BoxShape.circle),
          child: Icon(Icons.check_rounded, size: 16, color: jc.onOrange),
        );
      case PipelineStepState.current:
        return AnimatedBuilder(
          animation: pulse,
          builder: (_, __) {
            final ringAlpha = 0.18 + (pulse.value * 0.25);
            return Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: jc.orange.withValues(alpha: ringAlpha),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: jc.orange, shape: BoxShape.circle),
              ),
            );
          },
        );
      case PipelineStepState.future:
        return CustomPaint(
          painter: _DashedCirclePainter(color: jc.muted),
          child: const SizedBox(width: 28, height: 28),
        );
      case PipelineStepState.terminalError:
        return Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: jc.stampRed, shape: BoxShape.circle),
          child: Icon(Icons.close_rounded, size: 16, color: jc.onOrange),
        );
    }
  }
}

class _PipeSegmentPainter extends CustomPainter {
  final Color color;
  final bool dashed;

  _PipeSegmentPainter({required this.color, required this.dashed});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    final x = size.width / 2;
    if (!dashed) {
      canvas.drawLine(Offset(x, 2), Offset(x, size.height - 2), paint);
      return;
    }
    double y = 3;
    while (y < size.height - 3) {
      canvas.drawLine(Offset(x, y), Offset(x, (y + 5).clamp(0, size.height - 3)), paint);
      y += 10;
    }
  }

  @override
  bool shouldRepaint(covariant _PipeSegmentPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.dashed != dashed;
}

class _DashedCirclePainter extends CustomPainter {
  final Color color;

  _DashedCirclePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final path = Path()..addOval(Rect.fromLTWH(2, 2, size.width - 4, size.height - 4));
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, (d + 4).clamp(0, metric.length)), paint);
        d += 8;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) => oldDelegate.color != color;
}
