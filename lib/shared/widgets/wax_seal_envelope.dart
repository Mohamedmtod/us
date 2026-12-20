import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/starry_tokens.dart';

/// Handcrafted animated wax-seal envelope used in the Gift Intro and
/// Welcome Envelope screens. All colors derive strictly from [tokens].
class WaxSealEnvelope extends StatelessWidget {
  const WaxSealEnvelope({
    super.key,
    required this.tokens,
    this.openProgress = 0.0,
    this.pulseValue = 0.0,
    this.width = 220,
    this.height = 148,
  });

  final StarryTokens tokens;

  /// `0.0` = sealed, `1.0` = top flap hinged fully open.
  final double openProgress;

  /// `0.0..1.0` gentle breathing pulse applied to the wax-seal aura.
  final double pulseValue;

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    // Reserve headroom above the envelope body so the opening flap never clips.
    final canvasHeight = height * 1.32;
    return SizedBox(
      width: width,
      height: canvasHeight,
      child: CustomPaint(
        painter: _WaxSealEnvelopePainter(
          tokens: tokens,
          openProgress: openProgress.clamp(0.0, 1.0),
          pulseValue: pulseValue.clamp(0.0, 1.0),
          bodyHeight: height,
        ),
      ),
    );
  }
}

class _WaxSealEnvelopePainter extends CustomPainter {
  _WaxSealEnvelopePainter({
    required this.tokens,
    required this.openProgress,
    required this.pulseValue,
    required this.bodyHeight,
  });

  final StarryTokens tokens;
  final double openProgress;
  final double pulseValue;
  final double bodyHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final topOffset = size.height - bodyHeight;
    final bodyRect = Rect.fromLTWH(0, topOffset, size.width, bodyHeight);
    final bodyRRect = RRect.fromRectAndRadius(
      bodyRect,
      const Radius.circular(AppRadius.control),
    );
    final center = bodyRect.center;

    // 1. Soft atmospheric radial aura behind the envelope.
    final auraRadius = math.max(size.width, bodyHeight) * (0.62 + 0.05 * pulseValue);
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          tokens.glow.withValues(alpha: 0.30 + 0.14 * pulseValue),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: auraRadius));
    canvas.drawCircle(center, auraRadius, auraPaint);

    // 2. Envelope body & subtle inner depth.
    final bodyPaint = Paint()..color = tokens.glassSurfaceStrong;
    canvas.drawRRect(bodyRRect, bodyPaint);

    // Inner recessed pocket tint visible when the flap opens.
    if (openProgress > 0.05) {
      final innerRect = Rect.fromLTWH(
        bodyRect.left + 10,
        bodyRect.top + 8,
        bodyRect.width - 20,
        bodyRect.height * 0.45,
      );
      canvas.drawRect(
        innerRect,
        Paint()..color = tokens.sheetSurface.withValues(alpha: 0.65 * openProgress),
      );
    }

    // 3. Lower pocket diagonal fold creases.
    final creasePaint = Paint()
      ..color = tokens.glassBorder.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;
    final leftCrease = Path()
      ..moveTo(bodyRect.left + 8, bodyRect.bottom - 8)
      ..lineTo(bodyRect.center.dx - 16, bodyRect.center.dy + 6);
    final rightCrease = Path()
      ..moveTo(bodyRect.right - 8, bodyRect.bottom - 8)
      ..lineTo(bodyRect.center.dx + 16, bodyRect.center.dy + 6);
    canvas.drawPath(leftCrease, creasePaint);
    canvas.drawPath(rightCrease, creasePaint);

    // 4. Outer envelope border.
    final borderPaint = Paint()
      ..color = tokens.glassBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(bodyRRect, borderPaint);

    // 5. Animated triangular top flap hinged at the top edge.
    final tipY = bodyRect.top +
        bodyHeight * (0.56 - (0.84 * openProgress));
    final tipDir = 1.0 - (2.0 * openProgress);
    final flapPath = Path()
      ..moveTo(bodyRect.left + 2, bodyRect.top + 10)
      ..quadraticBezierTo(bodyRect.left + 6, bodyRect.top, bodyRect.left + 16, bodyRect.top)
      ..lineTo(bodyRect.right - 16, bodyRect.top)
      ..quadraticBezierTo(bodyRect.right - 6, bodyRect.top, bodyRect.right - 2, bodyRect.top + 10)
      ..lineTo(bodyRect.center.dx + 10, tipY - (6.0 * tipDir))
      ..quadraticBezierTo(
        bodyRect.center.dx,
        tipY + (4.0 * tipDir),
        bodyRect.center.dx - 10,
        tipY - (6.0 * tipDir),
      )
      ..close();

    final flapFillColor = Color.lerp(
      tokens.sheetSurface,
      tokens.glassSurface,
      openProgress,
    )!;
    canvas.drawPath(flapPath, Paint()..color = flapFillColor);
    canvas.drawPath(
      flapPath,
      Paint()
        ..color = tokens.controlBorder.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35,
    );

    // 6. Glowing wax seal centered on the flap tip (fades out as flap opens).
    if (openProgress < 0.5) {
      final sealAlpha = (1.0 - (openProgress * 2.0)).clamp(0.0, 1.0);
      final sealCenter = Offset(bodyRect.center.dx, tipY - 2);
      const sealRadius = 22.0;

      // Soft pulsing outer halo ring.
      canvas.drawCircle(
        sealCenter,
        sealRadius + 5 + (5 * pulseValue),
        Paint()
          ..color = tokens.accent.withValues(alpha: (0.22 + 0.16 * pulseValue) * sealAlpha),
      );

      // Slightly irregular wax disc.
      canvas.drawCircle(
        sealCenter,
        sealRadius,
        Paint()..color = tokens.accent.withValues(alpha: sealAlpha),
      );
      canvas.drawCircle(
        sealCenter,
        sealRadius - 4,
        Paint()
          ..color = tokens.accentOnSurface.withValues(alpha: 0.45 * sealAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );

      // Clean centered heart stamp inside the wax seal.
      _drawHeart(
        canvas,
        sealCenter + const Offset(0, 1),
        9.0,
        tokens.onAccent.withValues(alpha: sealAlpha),
      );
    }
  }

  void _drawHeart(Canvas canvas, Offset center, double size, Color color) {
    final p = Path();
    p.moveTo(center.dx, center.dy + size * 0.72);
    p.cubicTo(
      center.dx - size * 1.15,
      center.dy + size * 0.05,
      center.dx - size * 0.95,
      center.dy - size * 0.85,
      center.dx,
      center.dy - size * 0.25,
    );
    p.cubicTo(
      center.dx + size * 0.95,
      center.dy - size * 0.85,
      center.dx + size * 1.15,
      center.dy + size * 0.05,
      center.dx,
      center.dy + size * 0.72,
    );
    p.close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _WaxSealEnvelopePainter oldDelegate) {
    return oldDelegate.openProgress != openProgress ||
        oldDelegate.pulseValue != pulseValue ||
        oldDelegate.tokens != tokens ||
        oldDelegate.bodyHeight != bodyHeight;
  }
}
