import 'package:flutter/material.dart';

import '../../core/theme/starry_tokens.dart';
import '../animations/day_night_ambience.dart';

/// Shared Starry Twilight / Day-Night ambience gradient supporting all 6
/// curated themes (3 Dark with night starfield / 3 Light editorial & clean).
class StarryBackdrop extends StatelessWidget {
  const StarryBackdrop({
    super.key,
    required this.child,
    this.localNow,
    this.animate = false,
  });

  final Widget child;
  final DateTime? localNow;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final config = DayNightAmbience.resolve(
      localNow ?? DateTime.now(),
      brightness: brightness,
      tokens: context.starry,
    );

    return Stack(
      fit: StackFit.passthrough,
      children: [
        AnimatedContainer(
          duration: Duration(milliseconds: animate ? 2000 : 0),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: config.colors,
            ),
          ),
          child: child,
        ),
        if (isDark && (config.showStars || animate))
          Positioned.fill(
            child: StarrySkyOverlay(
              animate: animate,
              isDark: isDark,
              showStars: config.showStars,
            ),
          ),
      ],
    );
  }
}
