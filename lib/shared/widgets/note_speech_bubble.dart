import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/starry_tokens.dart';
import '../../core/theme/theme.dart';

/// Cute rounded speech bubble with a downward pointer tail displayed near the
/// sender's head on the Home Hero Card when a recent note (< 6h) is active.
class NoteSpeechBubble extends StatelessWidget {
  const NoteSpeechBubble({
    super.key,
    required this.text,
    required this.animate,
    this.isPartner = false,
  });

  final String text;
  final bool animate;
  final bool isPartner;

  @override
  Widget build(BuildContext context) {
    final tokens = context.starry;
    final borderColor = isPartner ? tokens.accent : tokens.secondaryAccent;

    final bubble = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 140),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s8,
          ),
          decoration: BoxDecoration(
            color: tokens.glassSurfaceStrong,
            borderRadius: BorderRadius.circular(AppRadius.control),
            border: Border.all(
              color: borderColor.withValues(alpha: 0.85),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: borderColor.withValues(alpha: 0.22),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontFamily: AppTheme.cuteArabicFontFamily,
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
          ),
        ),
        SizedBox(
          width: 16,
          height: 8,
          child: CustomPaint(
            painter: _BubbleTailPainter(
              fillColor: tokens.glassSurfaceStrong,
              borderColor: borderColor.withValues(alpha: 0.85),
            ),
          ),
        ),
      ],
    );

    if (!animate) return bubble;
    return bubble
        .animate()
        .fadeIn(duration: 320.ms)
        .scale(
          begin: const Offset(0.85, 0.85),
          end: const Offset(1.0, 1.0),
          duration: 380.ms,
          curve: Curves.easeOutBack,
        )
        .then()
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .moveY(begin: 0, end: -2.5, duration: 1800.ms, curve: Curves.easeInOut);
  }
}

class _BubbleTailPainter extends CustomPainter {
  const _BubbleTailPainter({
    required this.fillColor,
    required this.borderColor,
  });

  final Color fillColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(2, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width - 2, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = fillColor);

    final edgePath = Path()
      ..moveTo(2, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width - 2, 0);
    canvas.drawPath(
      edgePath,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _BubbleTailPainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.borderColor != borderColor;
}
