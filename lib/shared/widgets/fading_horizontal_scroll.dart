import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';

import '../animations/day_night_ambience.dart';
import '../../core/theme/starry_tokens.dart';

/// Wraps a horizontal scrollable row with a subtle trailing edge fade so
/// clipped chips clearly signal horizontal scrollability without harsh cutoffs.
class FadingHorizontalScroll extends StatelessWidget {
  const FadingHorizontalScroll({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final opaque = context.starry.textPrimary;

    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: isRtl ? Alignment.centerRight : Alignment.centerLeft,
        end: isRtl ? Alignment.centerLeft : Alignment.centerRight,
        colors: [opaque, opaque, Colors.transparent],
        stops: const [0.0, 0.88, 1.0],
      ).createShader(bounds),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.s16),
        child: child,
      ),
    );
  }
}

/// Resolves the ambience greeting icon dynamically from the local time phase.
IconData ambienceGreetingIcon(DateTime localNow) {
  switch (DayNightAmbience.phaseForHour(localNow.hour)) {
    case DayPhase.morning:
      return AppIcons.sun;
    case DayPhase.afternoon:
      return AppIcons.sunFill;
    case DayPhase.sunset:
      return AppIcons.twilight;
    case DayPhase.night:
      return AppIcons.moon;
  }
}
