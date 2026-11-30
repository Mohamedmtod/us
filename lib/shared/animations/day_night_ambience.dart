import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';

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

  static AmbienceConfig resolve(
    DateTime localNow, {
    required Brightness brightness,
  }) {
    final phase = phaseForHour(localNow.hour);
    final isDark = brightness == Brightness.dark;

    switch (phase) {
      case DayPhase.morning:
        return AmbienceConfig(
          phase: phase,
          colors: isDark
              ? const [Color(0xFF1A2B6D), Color(0xFF0F4456)]
              : const [Color(0xFFF9E5B8), Color(0xFFE8DFF5)],
          showStars: false,
        );
      case DayPhase.afternoon:
        return AmbienceConfig(
          phase: phase,
          colors: isDark
              ? const [Color(0xFF1D3575), Color(0xFF0F4456)]
              : const [Color(0xFFF5DCC8), Color(0xFFE8DFF5)],
          showStars: false,
        );
      case DayPhase.sunset:
        return AmbienceConfig(
          phase: phase,
          colors: isDark
              ? const [AppColors.deepTwilightPurple, AppColors.midnightNavy]
              : const [Color(0xFFE8D5F2), Color(0xFFD8D0F0)],
          showStars: isDark,
        );
      case DayPhase.night:
        return AmbienceConfig(
          phase: phase,
          colors: isDark
              ? const [AppColors.midnightNavy, AppColors.deepPineTeal]
              : const [AppColors.lightBackground, Color(0xFFDCD6F2)],
          showStars: true,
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
  });

  final bool animate;
  final bool isDark;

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
      duration: const Duration(seconds: 4),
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
        _controller.repeat(reverse: true);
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
    return RepaintBoundary(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _StarsPainter(
                phase: widget.animate ? _controller.value : 0.35,
                starColor: widget.isDark
                    ? AppColors.darkText
                    : AppColors.deepTwilightPurple,
                baseAlpha: widget.isDark ? 0.55 : 0.22,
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
    required this.baseAlpha,
  });

  final double phase;
  final Color starColor;
  final double baseAlpha;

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
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < _stars.length; i++) {
      final point = _stars[i];
      final twinkle = 0.5 + 0.5 * math.sin((phase * math.pi * 2) + i * 0.9);
      paint.color = starColor.withValues(alpha: baseAlpha * (0.45 + 0.55 * twinkle));
      final radius = (i % 3 == 0) ? 1.8 : 1.2;
      canvas.drawCircle(
        Offset(point.dx * size.width, point.dy * size.height),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarsPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.starColor != starColor ||
        oldDelegate.baseAlpha != baseAlpha;
  }
}
