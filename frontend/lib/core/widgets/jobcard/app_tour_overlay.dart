import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:serviflow/core/theme/app_theme.dart';
import 'package:serviflow/l10n/app_localizations.dart';

/// Describes a single spotlight step in the interactive ServiFlow feature tour.
class AppTourStep {
  final GlobalKey targetKey;
  final String title;
  final String body;
  final double targetRadius;
  final EdgeInsets targetPadding;
  final bool scrollToTarget;

  /// Optional fractional sub-rect inside [targetKey]'s render box (values 0..1),
  /// useful for spotlighting a single tab inside a NavigationBar.
  final Rect? subRectFraction;

  const AppTourStep({
    required this.targetKey,
    required this.title,
    required this.body,
    this.targetRadius = 14,
    this.targetPadding = const EdgeInsets.all(6),
    this.scrollToTarget = true,
    this.subRectFraction,
  });
}

/// Launches the modal spotlight tour in the root overlay and returns the [OverlayEntry]
/// so callers can dispose it safely if unmounted early.
OverlayEntry showJobCardAppTour(
  BuildContext context, {
  required List<AppTourStep> steps,
  required VoidCallback onFinish,
}) {
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (overlayContext) => _AppTourOverlay(
      steps: steps,
      onClose: () {
        if (entry.mounted) {
          entry.remove();
        }
        onFinish();
      },
    ),
  );
  Overlay.of(context, rootOverlay: true).insert(entry);
  return entry;
}

class _AppTourOverlay extends StatefulWidget {
  final List<AppTourStep> steps;
  final VoidCallback onClose;

  const _AppTourOverlay({
    required this.steps,
    required this.onClose,
  });

  @override
  State<_AppTourOverlay> createState() => _AppTourOverlayState();
}

class _AppTourOverlayState extends State<_AppTourOverlay> {
  late List<AppTourStep> _activeSteps;
  int _index = 0;
  Rect? _holeRect;
  bool _measuring = true;

  @override
  void initState() {
    super.initState();
    _activeSteps = widget.steps
        .where((s) => s.targetKey.currentContext != null)
        .toList(growable: false);
    if (_activeSteps.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onClose();
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusStep(0));
    }
  }

  Future<void> _focusStep(int nextIndex) async {
    if (!mounted) return;
    if (nextIndex < 0 || nextIndex >= _activeSteps.length) {
      widget.onClose();
      return;
    }

    setState(() {
      _index = nextIndex;
      _measuring = true;
    });

    final step = _activeSteps[nextIndex];
    final targetCtx = step.targetKey.currentContext;
    if (targetCtx == null || !targetCtx.mounted) {
      if (nextIndex + 1 < _activeSteps.length) {
        await _focusStep(nextIndex + 1);
      } else {
        widget.onClose();
      }
      return;
    }

    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (step.scrollToTarget) {
      try {
        await Scrollable.ensureVisible(
          targetCtx,
          duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: 0.35,
        );
      } catch (_) {
        // Non-scrollable targets (e.g. bottom NavigationBar) ignore ensureVisible.
      }
    }

    final frameDone = Completer<void>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!frameDone.isCompleted) frameDone.complete();
    });
    WidgetsBinding.instance.scheduleFrame();
    await frameDone.future;
    if (!mounted) return;

    final refreshedCtx = step.targetKey.currentContext;
    final renderObj = refreshedCtx?.findRenderObject();
    if (renderObj is! RenderBox || !renderObj.hasSize) {
      widget.onClose();
      return;
    }

    final origin = renderObj.localToGlobal(Offset.zero);
    Rect rect = origin & renderObj.size;
    final sub = step.subRectFraction;
    if (sub != null) {
      rect = Rect.fromLTWH(
        rect.left + rect.width * sub.left,
        rect.top + rect.height * sub.top,
        rect.width * sub.width,
        rect.height * sub.height,
      );
    }

    final pad = step.targetPadding;
    final padded = Rect.fromLTRB(
      rect.left - pad.left,
      rect.top - pad.top,
      rect.right + pad.right,
      rect.bottom + pad.bottom,
    );

    if (!mounted) return;
    setState(() {
      _holeRect = padded;
      _measuring = false;
    });
  }

  void _next() {
    HapticFeedback.selectionClick();
    if (_index + 1 >= _activeSteps.length) {
      widget.onClose();
    } else {
      unawaited(_focusStep(_index + 1));
    }
  }

  void _prev() {
    if (_index <= 0) return;
    HapticFeedback.selectionClick();
    unawaited(_focusStep(_index - 1));
  }

  @override
  Widget build(BuildContext context) {
    if (_activeSteps.isEmpty) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final jc = context.jobColors;
    final mq = MediaQuery.of(context);
    final screen = mq.size;
    final safeTop = mq.padding.top + 12;
    final safeBottom = mq.padding.bottom + 12;
    final step = _activeSteps[_index];
    final hole = _holeRect;
    final isLast = _index == _activeSteps.length - 1;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    const bubbleHPad = 16.0;
    const tailHeight = 11.0;
    final bubbleWidth = math.min(screen.width - bubbleHPad * 2, 380.0);

    // Choose whether to anchor the callout below, above, or overlaid at bottom on tight viewports.
    bool placeBelow = true;
    bool showTail = true;
    double bubbleLeft = (screen.width - bubbleWidth) / 2;
    double topBound = safeTop;
    double bottomBound = safeBottom;
    double tailXInBubble = bubbleWidth / 2;

    if (hole != null) {
      final spaceBelow = (screen.height - safeBottom) - hole.bottom - 14;
      final spaceAbove = hole.top - safeTop - 14;

      bubbleLeft = (hole.center.dx - bubbleWidth / 2)
          .clamp(bubbleHPad, math.max(bubbleHPad, screen.width - bubbleHPad - bubbleWidth));
      tailXInBubble = (hole.center.dx - bubbleLeft).clamp(28.0, bubbleWidth - 28.0);

      if (spaceBelow < 180 && spaceAbove < 180) {
        // Tall target fills most of viewport: pin callout cleanly at bottom edge.
        placeBelow = false;
        showTail = false;
        topBound = safeTop;
        bottomBound = safeBottom;
      } else if (spaceBelow >= 235 || spaceBelow >= spaceAbove) {
        placeBelow = true;
        topBound = (hole.bottom + 8).clamp(safeTop, screen.height - safeBottom - 160);
        bottomBound = safeBottom;
      } else {
        placeBelow = false;
        topBound = safeTop;
        bottomBound = (screen.height - hole.top + 8).clamp(safeBottom, screen.height - safeTop - 160);
      }
    }

    final availableHeight = math.max(120.0, screen.height - topBound - bottomBound);
    final bubbleCard = Material(
      color: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: bubbleWidth,
          maxHeight: math.min(screen.height * 0.54, availableHeight - (showTail ? tailHeight : 0)),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: jc.paperObject,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: jc.paperObjectBorder, width: 1.8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.32),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: jc.orangeTint,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: jc.orange, width: 1),
                      ),
                      child: Text(
                        l10n.tourStepBadge(_index + 1, _activeSteps.length),
                        style: AppTheme.mono(
                          context,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: jc.orange,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        _activeSteps.length,
                        (i) => Container(
                          width: i == _index ? 16 : 6,
                          height: 6,
                          margin: const EdgeInsets.only(left: 4),
                          decoration: BoxDecoration(
                            color: i == _index
                                ? jc.orange
                                : jc.onPaperObjectMuted.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  step.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: jc.onPaperObject,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  step.body,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: jc.onPaperObjectMuted,
                        height: 1.4,
                      ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    TextButton(
                      onPressed: widget.onClose,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: Text(
                        l10n.tourSkip,
                        style: TextStyle(color: jc.onPaperObjectMuted),
                      ),
                    ),
                    if (_index > 0) ...[
                      const SizedBox(width: 4),
                      TextButton(
                        onPressed: _prev,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        child: Text(
                          l10n.tourBack,
                          style: TextStyle(color: jc.onPaperObject),
                        ),
                      ),
                    ],
                    const Spacer(),
                    FilledButton(
                      onPressed: _next,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                      ),
                      child: Text(isLast ? l10n.tourDone : l10n.tourNext),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final tailWidget = SizedBox(
      width: bubbleWidth,
      height: tailHeight,
      child: CustomPaint(
        painter: _CalloutTailPainter(
          tipX: tailXInBubble,
          pointUp: placeBelow,
          fillColor: jc.paperObject,
          borderColor: jc.paperObjectBorder,
        ),
      ),
    );

    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        container: true,
        label: '${step.title}. ${step.body}',
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: CustomPaint(
                  painter: _SpotlightScrimPainter(
                    holeRect: hole,
                    radius: step.targetRadius,
                    scrimColor: Colors.black.withValues(alpha: 0.72),
                    highlightColor: jc.orange,
                  ),
                ),
              ),
            ),
            if (!_measuring && hole != null)
              Positioned(
                left: bubbleLeft,
                top: topBound,
                bottom: bottomBound,
                width: bubbleWidth,
                child: Align(
                  alignment: placeBelow ? Alignment.topCenter : Alignment.bottomCenter,
                  child: AnimatedOpacity(
                    opacity: _measuring ? 0 : 1,
                    duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showTail && placeBelow) tailWidget,
                        Flexible(child: bubbleCard),
                        if (showTail && !placeBelow) tailWidget,
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SpotlightScrimPainter extends CustomPainter {
  final Rect? holeRect;
  final double radius;
  final Color scrimColor;
  final Color highlightColor;

  _SpotlightScrimPainter({
    required this.holeRect,
    required this.radius,
    required this.scrimColor,
    required this.highlightColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    if (holeRect == null) {
      canvas.drawPath(full, Paint()..color = scrimColor);
      return;
    }

    final rrect = RRect.fromRectAndRadius(holeRect!, Radius.circular(radius));
    final cutout = Path()..addRRect(rrect);
    final combined = Path.combine(PathOperation.difference, full, cutout);
    canvas.drawPath(combined, Paint()..color = scrimColor);

    canvas.drawRRect(
      rrect,
      Paint()
        ..color = highlightColor.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = highlightColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightScrimPainter oldDelegate) =>
      oldDelegate.holeRect != holeRect ||
      oldDelegate.radius != radius ||
      oldDelegate.scrimColor != scrimColor ||
      oldDelegate.highlightColor != highlightColor;
}

class _CalloutTailPainter extends CustomPainter {
  final double tipX;
  final bool pointUp;
  final Color fillColor;
  final Color borderColor;

  _CalloutTailPainter({
    required this.tipX,
    required this.pointUp,
    required this.fillColor,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const halfBase = 10.0;
    final path = Path();
    if (pointUp) {
      path
        ..moveTo(tipX - halfBase, size.height + 1.5)
        ..lineTo(tipX, 0)
        ..lineTo(tipX + halfBase, size.height + 1.5)
        ..close();
    } else {
      path
        ..moveTo(tipX - halfBase, -1.5)
        ..lineTo(tipX, size.height)
        ..lineTo(tipX + halfBase, -1.5)
        ..close();
    }

    canvas.drawPath(path, Paint()..color = fillColor);

    final edgePath = Path();
    if (pointUp) {
      edgePath
        ..moveTo(tipX - halfBase, size.height)
        ..lineTo(tipX, 0)
        ..lineTo(tipX + halfBase, size.height);
    } else {
      edgePath
        ..moveTo(tipX - halfBase, 0)
        ..lineTo(tipX, size.height)
        ..lineTo(tipX + halfBase, 0);
    }
    canvas.drawPath(
      edgePath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CalloutTailPainter oldDelegate) =>
      oldDelegate.tipX != tipX ||
      oldDelegate.pointUp != pointUp ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.borderColor != borderColor;
}
