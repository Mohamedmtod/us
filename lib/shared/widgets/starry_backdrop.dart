import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';

/// Shared Starry Twilight background gradient supporting both Dark and Light modes.
class StarryBackdrop extends StatelessWidget {
  const StarryBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = isDark
        ? const [AppColors.midnightNavy, AppColors.deepPineTeal]
        : const [AppColors.lightBackground, Color(0xFFEBE6FA)];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      child: child,
    );
  }
}
