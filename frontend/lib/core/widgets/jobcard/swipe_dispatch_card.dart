import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:serviflow/core/theme/app_theme.dart';

/// A horizontally swipeable dispatch card revealing Approve/Complete (right) and Reject (left),
/// paired with accessible fallback action buttons.
class SwipeDispatchCard extends StatefulWidget {
  final Widget child;
  final List<String> allowedNextStatuses;
  final ValueChanged<String> onAction;
  final String approveLabel;
  final String completeLabel;
  final String rejectLabel;

  const SwipeDispatchCard({
    super.key,
    required this.child,
    required this.allowedNextStatuses,
    required this.onAction,
    required this.approveLabel,
    required this.completeLabel,
    required this.rejectLabel,
  });

  @override
  State<SwipeDispatchCard> createState() => _SwipeDispatchCardState();
}

class _SwipeDispatchCardState extends State<SwipeDispatchCard> {
  static const double _triggerThreshold = 84.0;
  double _dragX = 0;

  String? get _rightTarget {
    if (widget.allowedNextStatuses.contains('approved')) return 'approved';
    if (widget.allowedNextStatuses.contains('completed')) return 'completed';
    return null;
  }

  String? get _leftTarget {
    if (widget.allowedNextStatuses.contains('rejected')) return 'rejected';
    return null;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final next = _dragX + details.delta.dx;
    if (next > 0 && _rightTarget == null) return;
    if (next < 0 && _leftTarget == null) return;
    setState(() => _dragX = next.clamp(-140.0, 140.0));
  }

  void _onDragEnd(DragEndDetails _) {
    final rightTarget = _rightTarget;
    final leftTarget = _leftTarget;
    if (_dragX >= _triggerThreshold && rightTarget != null) {
      HapticFeedback.mediumImpact();
      setState(() => _dragX = 0);
      widget.onAction(rightTarget);
      return;
    }
    if (_dragX <= -_triggerThreshold && leftTarget != null) {
      HapticFeedback.mediumImpact();
      setState(() => _dragX = 0);
      widget.onAction(leftTarget);
      return;
    }
    setState(() => _dragX = 0);
  }

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    final rightTarget = _rightTarget;
    final leftTarget = _leftTarget;
    final canSwipe = rightTarget != null || leftTarget != null;
    final isSwipingRight = _dragX > 0;
    final rightText = rightTarget == 'completed' ? widget.completeLabel : widget.approveLabel;

    return Stack(
      children: [
        if (canSwipe)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: isSwipingRight ? jc.verifiedGreen : jc.stampRed,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: jc.paperObjectBorder, width: 1.5),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment:
                    isSwipingRight ? MainAxisAlignment.start : MainAxisAlignment.end,
                children: [
                  if (isSwipingRight && rightTarget != null) ...[
                    Icon(Icons.check_rounded, color: jc.onOrange),
                    const SizedBox(width: 8),
                    Text(
                      rightText.toUpperCase(),
                      style: AppTheme.mono(context, fontSize: 13, color: jc.onOrange),
                    ),
                  ],
                  if (!isSwipingRight && leftTarget != null) ...[
                    Text(
                      widget.rejectLabel.toUpperCase(),
                      style: AppTheme.mono(context, fontSize: 13, color: jc.onOrange),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.close_rounded, color: jc.onOrange),
                  ],
                ],
              ),
            ),
          ),
        GestureDetector(
          onHorizontalDragUpdate: canSwipe ? _onDragUpdate : null,
          onHorizontalDragEnd: canSwipe ? _onDragEnd : null,
          child: AnimatedContainer(
            duration: _dragX == 0 ? const Duration(milliseconds: 180) : Duration.zero,
            transform: Matrix4.translationValues(_dragX, 0, 0),
            child: Material(
              color: jc.paperObject,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: jc.paperObjectBorder, width: 1.5),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    widget.child,
                    if (widget.allowedNextStatuses.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.end,
                        children: widget.allowedNextStatuses.map((next) {
                          final isReject = next == 'rejected';
                          final label = switch (next) {
                            'approved' => widget.approveLabel,
                            'completed' => widget.completeLabel,
                            'rejected' => widget.rejectLabel,
                            _ => next,
                          };
                          final paperActionColor = jc.paperObjectStatusColor(next);
                          return isReject
                              ? OutlinedButton(
                                  onPressed: () {
                                    HapticFeedback.mediumImpact();
                                    widget.onAction(next);
                                  },
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(96, 48),
                                    foregroundColor: paperActionColor,
                                    side: BorderSide(color: paperActionColor, width: 1.4),
                                  ),
                                  child: Text(label),
                                )
                              : FilledButton(
                                  onPressed: () {
                                    HapticFeedback.mediumImpact();
                                    widget.onAction(next);
                                  },
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(112, 48),
                                    backgroundColor: paperActionColor,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: Text(label),
                                );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
