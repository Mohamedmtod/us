import 'package:flutter/material.dart';

import '../../data/models/user_model.dart';
import 'colors.dart';

/// Curated outfit color presets and HEX conversion helpers for ADR-ENV-19.
/// Kept inside `lib/core/theme/` per `day10_design_system_test.dart`.
class OutfitColorPreset {
  const OutfitColorPreset({
    required this.hex,
    required this.color,
    this.label = '',
  });

  final String hex;
  final Color color;
  final String label;
}

class OutfitPalette {
  OutfitPalette._();

  static const Color defaultBoyHoodie = Color(0xFF712C3B);
  static const Color defaultBoyPants = Color(0xFFA6A9B6);
  static const Color defaultGirlHijab = Color(0xFF9B82DA);
  static const Color defaultGirlTop = Color(0xFFF3E6D3);
  static const Color defaultGirlSkirt = Color(0xFF3E2B68);

  static Color defaultColorForPiece(GarmentPiece piece) {
    switch (piece) {
      case GarmentPiece.boyHoodie:
        return defaultBoyHoodie;
      case GarmentPiece.boyPants:
        return defaultBoyPants;
      case GarmentPiece.girlHijab:
        return defaultGirlHijab;
      case GarmentPiece.girlTop:
        return defaultGirlTop;
      case GarmentPiece.girlSkirt:
        return defaultGirlSkirt;
    }
  }

  static const List<OutfitColorPreset> curatedPresets = [
    OutfitColorPreset(hex: '#1F6F5B', color: Color(0xFF1F6F5B), label: 'Emerald'),
    OutfitColorPreset(hex: '#1F4B8E', color: Color(0xFF1F4B8E), label: 'Royal Navy'),
    OutfitColorPreset(hex: '#2F3645', color: Color(0xFF2F3645), label: 'Charcoal'),
    OutfitColorPreset(hex: '#6B46C1', color: Color(0xFF6B46C1), label: 'Twilight Violet'),
    OutfitColorPreset(hex: '#B85042', color: Color(0xFFB85042), label: 'Terracotta'),
    OutfitColorPreset(hex: '#D96B98', color: Color(0xFFD96B98), label: 'Soft Rose'),
    OutfitColorPreset(hex: '#2C7B91', color: Color(0xFF2C7B91), label: 'Calm Teal'),
    OutfitColorPreset(hex: '#D9B99B', color: Color(0xFFD9B99B), label: 'Warm Sand'),
    OutfitColorPreset(hex: '#1E222B', color: Color(0xFF1E222B), label: 'Obsidian Black'),
    OutfitColorPreset(hex: '#F4F4F6', color: Color(0xFFF4F4F6), label: 'Crisp White'),
  ];

  static Color? parseColor(String? raw) {
    final normalized = normalizeHexColor(raw);
    if (normalized == null) return null;
    final value = int.parse(normalized.substring(1), radix: 16);
    return Color(0xFF000000 | value);
  }

  static Color checkmarkColorFor(Color swatch) =>
      swatch.computeLuminance() < 0.35
          ? AppColors.darkText
          : AppColors.lightText;

  static const List<Color> hueGradientColors = [
    Color(0xFFE05252),
    Color(0xFFE0A852),
    Color(0xFF52C46B),
    Color(0xFF52B8E0),
    Color(0xFF6B52E0),
    Color(0xFFD952B8),
    Color(0xFFE05252),
  ];

  static String toHex(Color color) {
    final r = (color.r * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final g = (color.g * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final b = (color.b * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    return '#$r$g$b'.toUpperCase();
  }
}
