import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/starry_tokens.dart';

enum DayPhase { morning, afternoon, sunset, night }

class AmbienceConfig {
  const AmbienceConfig({
    required this.phase,
    required this.colors,
    required this.showStars,
  });

  final DayPhase phase;
  final List<Color> colors;
  final bool showStars;
}

/// Time-of-day ambience resolver supporting both Dark (default) and Light modes
/// with accessible contrast gradients (`CONTRACTS.md` & `ARCHITECTURE.md`).
class DayNightAmbience {
  DayNightAmbience._();

  static DayPhase phaseForHour(int hour) {
    if (hour >= 5 && hour < 12) return DayPhase.morning;
    if (hour >= 12 && hour < 17) return DayPhase.afternoon;
    if (hour >= 17 && hour < 20) return DayPhase.sunset;
    return DayPhase.night;
  }

  /// Gradient colors are palette-derived tints from [tokens] (or default
  /// dark/light [StarryTokens] when omitted).
  /// Light themes intentionally suppress night stars (ADR-ENV-26).
  static AmbienceConfig resolve(
    DateTime localNow, {
    required Brightness brightness,
    StarryTokens? tokens,
  }) {
    final phase = phaseForHour(localNow.hour);
    final isDark = brightness == Brightness.dark;
    final resolvedTokens =
        tokens ?? (isDark ? StarryTokens.dark : StarryTokens.light);

    switch (phase) {
      case DayPhase.morning:
        return AmbienceConfig(
          phase: phase,
          colors: [resolvedTokens.morningTint, resolvedTokens.backdropBottom],
          showStars: false,
        );
      case DayPhase.afternoon:
        return AmbienceConfig(
          phase: phase,
          colors: [resolvedTokens.afternoonTint, resolvedTokens.backdropBottom],
          showStars: false,
        );
      case DayPhase.sunset:
        return AmbienceConfig(
          phase: phase,
          colors: [resolvedTokens.sunsetTop, resolvedTokens.sunsetBottom],
          showStars: isDark,
        );
      case DayPhase.night:
        return AmbienceConfig(
          phase: phase,
          colors: [resolvedTokens.backdropTop, resolvedTokens.backdropBottom],
          showStars: isDark,
        );
    }
  }
}

/// Subtle night starfield painted inside a [RepaintBoundary] so frame repaints
/// are isolated and can pause cleanly under reduced-motion or background state.
class StarrySkyOverlay extends StatefulWidget {
  const StarrySkyOverlay({
    super.key,
    required this.animate,
    required this.isDark,
    this.showStars = true,
  });

  final bool animate;
  final bool isDark;
  final bool showStars;

  @override
  State<StarrySkyOverlay> createState() => _StarrySkyOverlayState();
}

class _StarrySkyOverlayState extends State<StarrySkyOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    _sync();
  }

  @override
  void didUpdateWidget(covariant StarrySkyOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _sync();
    }
  }

  void _sync() {
    if (widget.animate) {
      if (!_controller.isAnimating) {
        _controller.repeat();
      }
    } else {
      if (_controller.isAnimating) {
        _controller.stop();
      }
      if (_controller.value != 0.0) {
        _controller.value = 0.0;
      }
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
    return RepaintBoundary(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _StarsPainter(
                phase: widget.animate ? _controller.value : 0.35,
                starColor: tokens.star,
                glowColor: tokens.glow,
                baseAlpha: widget.showStars
                    ? (widget.isDark ? 0.62 : 0.25)
                    : (widget.isDark ? 0.24 : 0.16),
                showShootingStar: widget.showStars && widget.animate,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _StarsPainter extends CustomPainter {
  const _StarsPainter({
    required this.phase,
    required this.starColor,
    required this.glowColor,
    required this.baseAlpha,
    required this.showShootingStar,
  });

  final double phase;
  final Color starColor;
  final Color glowColor;
  final double baseAlpha;
  final bool showShootingStar;

  static const _stars = [
    Offset(0.12, 0.09),
    Offset(0.28, 0.16),
    Offset(0.47, 0.07),
    Offset(0.68, 0.13),
    Offset(0.86, 0.08),
    Offset(0.19, 0.27),
    Offset(0.77, 0.24),
    Offset(0.91, 0.31),
    Offset(0.08, 0.42),
    Offset(0.59, 0.36),
    Offset(0.37, 0.22),
    Offset(0.83, 0.46),
    Offset(0.24, 0.64),
    Offset(0.73, 0.72),
    Offset(0.49, 0.81),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < _stars.length; i++) {
      final point = _stars[i];
      final twinkle = 0.5 + 0.5 * math.sin((phase * math.pi * 2) + i * 0.9);
      final driftY = 0.008 * math.sin((phase * math.pi * 2) + i * 1.3);
      paint.color = starColor.withValues(alpha: baseAlpha * (0.4 + 0.6 * twinkle));
      final radius = (i % 4 == 0) ? 2.4 : ((i % 3 == 0) ? 1.8 : 1.2);
      canvas.drawCircle(
        Offset(point.dx * size.width, (point.dy + driftY) * size.height),
        radius,
        paint,
      );
    }

    // Gentle shooting star once per 6s cycle during evening/night.
    if (showShootingStar && phase >= 0.72 && phase <= 0.92) {
      final p = (phase - 0.72) / 0.20;
      final fade = math.sin(p * math.pi).clamp(0.0, 1.0);
      final head = Offset(
        size.width * (0.82 - 0.52 * p),
        size.height * (0.08 + 0.14 * p),
      );
      final tail = Offset(head.dx + 42, head.dy - 14);
      final streakPaint = Paint()
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            starColor.withValues(alpha: fade * 0.85),
            glowColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromPoints(head, tail));
      canvas.drawLine(head, tail, streakPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarsPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.starColor != starColor ||
        oldDelegate.glowColor != glowColor ||
        oldDelegate.baseAlpha != baseAlpha ||
        oldDelegate.showShootingStar != showShootingStar;
  }
}
