import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/starry_tokens.dart';

/// One-shot radial particle burst (hearts, sparkles, and stars) played when an
/// accepted interaction moment reaches contact (`MomentKind.accept`).
///
/// Strictly respects Reduce Motion (`animate == false` renders nothing) and
/// guarantees at most one playback per non-null [playOnceId].
class CelebrationBurst extends StatefulWidget {
  const CelebrationBurst({
    super.key,
    required this.animate,
    this.playOnceId,
    this.size = 220,
    this.particleCount = 16,
  });

  final bool animate;
  final String? playOnceId;
  final double size;
  final int particleCount;

  @override
  State<CelebrationBurst> createState() => _CelebrationBurstState();
}

class _CelebrationBurstState extends State<CelebrationBurst>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  String? _lastPlayedId;
  bool _playedUnkeyed = false;

  @override
  void initState() {
    super.initState();
    _syncPlayback();
  }

  @override
  void didUpdateWidget(covariant CelebrationBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPlayback();
  }

  void _syncPlayback() {
    if (!widget.animate) {
      _controller?.stop();
      return;
    }
    final alreadyPlayed = widget.playOnceId != null
        ? _lastPlayedId == widget.playOnceId
        : _playedUnkeyed;
    if (alreadyPlayed) return;

    _lastPlayedId = widget.playOnceId;
    if (widget.playOnceId == null) _playedUnkeyed = true;

    final controller = _controller ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animate || _controller == null) {
      return const SizedBox.shrink();
    }

    final tokens = context.starry;
    final palette = <Color>[
      tokens.accent,
      tokens.glow,
      tokens.available,
      tokens.replyLater,
      tokens.textPrimary,
    ];

    return IgnorePointer(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller!,
          builder: (context, _) {
            final t = _controller!.value;
            if (t >= 1.0) return const SizedBox.shrink();
            return CustomPaint(
              painter: _CelebrationBurstPainter(
                progress: t,
                palette: palette,
                particleCount: widget.particleCount,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CelebrationBurstPainter extends CustomPainter {
  const _CelebrationBurstPainter({
    required this.progress,
    required this.palette,
    required this.particleCount,
  });

  final double progress;
  final List<Color> palette;
  final int particleCount;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.shortestSide * 0.46;
    final eased = Curves.easeOutCubic.transform(progress);
    final opacity = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);
    if (opacity <= 0.01) return;

    for (var i = 0; i < particleCount; i++) {
      final baseAngle = (i / particleCount) * math.pi * 2.0;
      final angle = baseAngle + (i.isEven ? 0.14 : -0.11);
      final speedScale = 0.65 + ((i % 4) * 0.12);
      final radius = maxRadius * eased * speedScale;
      final gravityY = 18.0 * progress * progress;

      final pos = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius + gravityY,
      );
      final color = palette[i % palette.length].withValues(alpha: opacity);
      final paint = Paint()..color = color;
      final particleScale = (1.0 - progress * 0.35).clamp(0.45, 1.0);

      switch (i % 3) {
        case 0:
          _drawHeart(canvas, pos, 5.5 * particleScale, paint);
        case 1:
          _drawSparkle(canvas, pos, 6.0 * particleScale, paint);
        default:
          canvas.drawCircle(pos, 3.2 * particleScale, paint);
      }
    }
  }

  void _drawHeart(Canvas canvas, Offset c, double s, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy + s * 0.45)
      ..cubicTo(
        c.dx - s * 1.1,
        c.dy - s * 0.25,
        c.dx - s * 0.55,
        c.dy - s * 1.15,
        c.dx,
        c.dy - s * 0.45,
      )
      ..cubicTo(
        c.dx + s * 0.55,
        c.dy - s * 1.15,
        c.dx + s * 1.1,
        c.dy - s * 0.25,
        c.dx,
        c.dy + s * 0.45,
      )
      ..close();
    canvas.drawPath(path, paint);
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Paint paint) {
    final inner = r * 0.32;
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + inner, c.dy - inner)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx + inner, c.dy + inner)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - inner, c.dy + inner)
      ..lineTo(c.dx - r, c.dy)
      ..lineTo(c.dx - inner, c.dy - inner)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CelebrationBurstPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.particleCount != particleCount;
  }
}
