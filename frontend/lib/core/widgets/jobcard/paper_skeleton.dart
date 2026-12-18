import 'package:flutter/material.dart';
import 'package:serviflow/core/theme/app_theme.dart';

/// Shimmer-free paper-tag skeleton loader with a gentle opacity pulse.
class PaperSkeleton extends StatefulWidget {
  final int count;
  final double height;

  const PaperSkeleton({
    super.key,
    this.count = 5,
    this.height = 88,
  });

  @override
  State<PaperSkeleton> createState() => _PaperSkeletonState();
}

class _PaperSkeletonState extends State<PaperSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jc = context.jobColors;
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        final alpha = 0.45 + (_controller.value * 0.4);
        return Opacity(
          opacity: alpha,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: widget.count,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, __) => Container(
              height: widget.height,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: jc.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: jc.hairline, width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: jc.paper,
                      shape: BoxShape.circle,
                      border: Border.all(color: jc.hairline, width: 1.4),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 14,
                          width: 170,
                          decoration: BoxDecoration(
                            color: jc.hairline.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          height: 11,
                          width: 110,
                          decoration: BoxDecoration(
                            color: jc.hairline.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 54,
                    height: 28,
                    decoration: BoxDecoration(
                      color: jc.orangeTint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
