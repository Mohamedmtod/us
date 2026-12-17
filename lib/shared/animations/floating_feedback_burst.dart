import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/starry_tokens.dart';

/// Lightweight one-shot floating mini-hearts / sparkles burst shown inside
/// controls after quick presets, gesture sends, or note sends.
class FloatingFeedbackBurst extends StatefulWidget {
  const FloatingFeedbackBurst({
    super.key,
    required this.triggerCount,
    required this.animate,
    this.child,
  });

  final int triggerCount;
  final bool animate;
  final Widget? child;

  @override
  State<FloatingFeedbackBurst> createState() => _FloatingFeedbackBurstState();
}

class _FloatingFeedbackBurstState extends State<FloatingFeedbackBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
  }

  @override
  void didUpdateWidget(covariant FloatingFeedbackBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerCount != oldWidget.triggerCount && widget.animate) {
      _controller.forward(from: 0.0);
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.starry;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        ?widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                if (!widget.animate || _controller.value <= 0.0 || _controller.value >= 1.0) {
                  return const SizedBox.shrink();
                }
                return CustomPaint(
                  painter: _FeedbackBurstPainter(
                    progress: _controller.value,
                    accent: tokens.accent,
                    glow: tokens.glow,
                    secondary: tokens.secondaryAccent,
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _FeedbackBurstPainter extends CustomPainter {
  const _FeedbackBurstPainter({
    required this.progress,
    required this.accent,
    required this.glow,
    required this.secondary,
  });

  final double progress;
  final Color accent;
  final Color glow;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final eased = Curves.easeOutCubic.transform(progress);
    final fade = (1.0 - progress).clamp(0.0, 1.0);
    if (fade <= 0.02) return;
    final paint = Paint()..style = PaintingStyle.fill;
    final origin = Offset(size.width * 0.5, size.height * 0.35);

    for (var i = 0; i < 8; i++) {
      final angle = -math.pi * 0.85 + (i / 7.0) * math.pi * 0.7;
      final dist = (22.0 + (i % 3) * 14.0) * eased;
      final p = Offset(
        origin.dx + math.cos(angle) * dist,
        origin.dy + math.sin(angle) * dist - 10 * eased,
      );
      paint.color = (i % 3 == 0 ? glow : (i.isEven ? accent : secondary))
          .withValues(alpha: fade * 0.85);
      canvas.drawCircle(p, 3.2 * (1.0 - 0.35 * progress), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FeedbackBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
