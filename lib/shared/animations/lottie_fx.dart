import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lottie/lottie.dart';

import '../../core/constants/activity_ids.dart';
import '../../core/constants/interaction_types.dart';
import '../../core/constants/mood_ids.dart';
import '../../core/theme/starry_tokens.dart';

/// Resolves an optional subtle ambient Lottie asset path from character status.
String? ambientLottieForStatus(ActivityId activity, MoodId mood) {
  if (activity == ActivityId.sleeping) return 'assets/lottie/zzz.json';
  if (activity == ActivityId.onBreak) return 'assets/lottie/steam.json';
  if (mood == MoodId.happy || mood == MoodId.missingYou) {
    return 'assets/lottie/hearts.json';
  }
  if (mood == MoodId.calm || mood == MoodId.sad || mood == MoodId.upset) {
    return 'assets/lottie/cloud.json';
  }
  if (activity == ActivityId.studying ||
      activity == ActivityId.coding ||
      activity == ActivityId.homework ||
      activity == ActivityId.working) {
    return 'assets/lottie/sparkles.json';
  }
  return null;
}

String takeoverLottieForInteraction(InteractionType type) {
  switch (type) {
    case InteractionType.hug:
      return 'assets/lottie/hug_takeover.json';
    case InteractionType.kiss:
      return 'assets/lottie/kiss_takeover.json';
    case InteractionType.cheerUp:
      return 'assets/lottie/cheer_up_takeover.json';
    case InteractionType.imHere:
    case InteractionType.thinkingOfYou:
    case InteractionType.goodNight:
      return 'assets/lottie/hearts.json';
  }
}

/// Renders a lightweight Lottie asset with automatic `reduce_motion`/lifecycle
/// pause support and a safe animated Flutter fallback if decoding fails.
class LottieFx extends StatelessWidget {
  const LottieFx({
    super.key,
    required this.assetPath,
    required this.animate,
    this.size = 44,
    this.repeat = true,
    this.fallbackIcon = AppIcons.sparklesFill,
    this.fallbackColor,
  });

  final String assetPath;
  final bool animate;
  final double size;
  final bool repeat;
  final IconData fallbackIcon;
  /// Defaults to the theme accent when null.
  final Color? fallbackColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Lottie.asset(
        assetPath,
        width: size,
        height: size,
        animate: animate,
        repeat: repeat,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _AnimatedFallbackFx(
          icon: fallbackIcon,
          color: fallbackColor ?? context.starry.accent,
          size: size * 0.65,
          animate: animate,
        ),
      ),
    );
  }
}

class _AnimatedFallbackFx extends StatelessWidget {
  const _AnimatedFallbackFx({
    required this.icon,
    required this.color,
    required this.size,
    required this.animate,
  });

  final IconData icon;
  final Color color;
  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final child = Icon(icon, size: size, color: color);
    if (!animate) return child;
    return child
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(
          begin: const Offset(0.92, 0.92),
          end: const Offset(1.08, 1.08),
          duration: 1200.ms,
          curve: Curves.easeInOut,
        )
        .fade(begin: 0.72, end: 1.0, duration: 1200.ms);
  }
}
