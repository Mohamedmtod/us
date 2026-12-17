import 'package:flutter/material.dart';

/// Starry Twilight color palette locked in `docs/CONTRACTS.md` section 12,
/// with high-contrast semantic tokens for >=4.5:1 text accessibility.
class AppColors {
  AppColors._();

  static const Color primaryLavender = Color(0xFF9681D9);
  static const Color lightLavenderText = Color(0xFFD7CBFB); // >= 8:1 on dark
  static const Color deepTwilightPurple = Color(0xFF463181);
  static const Color midnightNavy = Color(0xFF082674);
  static const Color royalBlue = Color(0xFF3365CA);
  static const Color calmTeal = Color(0xFF2C7B91);
  static const Color deepPineTeal = Color(0xFF0F4456);

  // Dark mode (default)
  static const Color darkText = Color(0xFFF5F3FF);
  static const Color darkMutedText = Color(0xFFD5D1EC); // >= 7:1 on dark surface
  static const Color darkSurface = Color(0xFF10355F);
  static const Color darkSheetNavy = Color(0xFF102854);
  static const Color darkGlassStrong = Color(0xFF143163);
  static const Color darkErrorBg = Color(0xFF4A1D2C);
  static const Color darkErrorText = Color(0xFFFFD6DD);

  // Modern Twilight preset (optional sleek obsidian-indigo, ADR-ENV-22)
  static const Color twilightObsidianTop = Color(0xFF061338);
  static const Color twilightIndigoBottom = Color(0xFF0D1B44);
  static const Color twilightGlassSurface = Color(0xFF13214E);
  static const Color twilightSheetSurface = Color(0xFF152456);
  static const Color twilightAccent = Color(0xFFA794F0);
  static const Color twilightAccentText = Color(0xFFE2D9FF);

  // Semantic can_call availability colors
  static const Color canCallDark = Color(0xFF4DD0A1);
  static const Color canCallLight = Color(0xFF147A58);

  // Light mode
  static const Color lightBackground = Color(0xFFF6F4FC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF1B1438);
  static const Color lightMutedText = Color(0xFF4A4268);
  static const Color lightBorder = Color(0xFFD6CFF2);
}
