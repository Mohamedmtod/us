import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/colors.dart';
import '../../data/models/interaction_model.dart';
import 'lottie_fx.dart';

/// 2-second warm takeover overlay shown once when `hug`, `kiss`, or `cheer_up`
/// arrives on HomeScreen.
class InteractionTakeoverOverlay extends StatefulWidget {
  const InteractionTakeoverOverlay({
    super.key,
    required this.interaction,
    required this.message,
    required this.animate,
    required this.onDismiss,
    this.duration = const Duration(seconds: 2),
  });

  final CoupleInteraction interaction;
  final String message;
  final bool animate;
  final VoidCallback onDismiss;
  final Duration duration;

  @override
  State<InteractionTakeoverOverlay> createState() =>
      _InteractionTakeoverOverlayState();
}

class _InteractionTakeoverOverlayState
    extends State<InteractionTakeoverOverlay> {
  Timer? _autoDismiss;

  @override
  void initState() {
    super.initState();
    _autoDismiss = Timer(widget.duration, () {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _autoDismiss?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lottiePath =
        takeoverLottieForInteraction(widget.interaction.interactionType);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget card = Container(
      constraints: const BoxConstraints(maxWidth: 320),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [
                  AppColors.deepTwilightPurple,
                  AppColors.midnightNavy,
                ]
              : const [
                  AppColors.lightCard,
                  Color(0xFFF0EBFF),
                ],
        ),
        border: Border.all(
          color: AppColors.primaryLavender.withValues(alpha: 0.6),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryLavender.withValues(alpha: 0.35),
            blurRadius: 32,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LottieFx(
            assetPath: lottiePath,
            animate: widget.animate,
            size: 108,
            repeat: true,
            fallbackIcon: Icons.favorite_rounded,
          ),
          const SizedBox(height: 12),
          Text(
            widget.message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );

    if (widget.animate) {
      card = card
          .animate()
          .fadeIn(duration: 240.ms)
          .scale(
            begin: const Offset(0.88, 0.88),
            end: const Offset(1.0, 1.0),
            duration: 360.ms,
            curve: Curves.elasticOut,
          );
    }

    return Positioned.fill(
      child: GestureDetector(
        onTap: widget.onDismiss,
        child: Container(
          color: AppColors.midnightNavy.withValues(alpha: 0.56),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(24),
          child: Semantics(
            liveRegion: true,
            label: widget.message,
            child: card,
          ),
        ),
      ),
    );
  }
}
