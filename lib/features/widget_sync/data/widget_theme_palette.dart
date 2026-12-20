import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../providers/theme_mode_provider.dart';

/// Single source of truth deriving Android/iOS widget palette HEX values
/// directly from [StarryTokens] so native widgets never drift (ADR-ENV-28).
class WidgetThemePalette {
  WidgetThemePalette._();

  static const List<String> paletteKeys = [
    'wt_bg_top',
    'wt_bg_mid',
    'wt_bg_bottom',
    'wt_glass',
    'wt_border',
    'wt_text_primary',
    'wt_text_secondary',
    'wt_accent',
    'wt_on_accent',
    'wt_accent_on_surface',
    'wt_heart',
    'wt_halo_boy',
    'wt_halo_girl',
    'wt_bubble_bg',
    'wt_bubble_me',
    'wt_bubble_partner',
    'wt_pill_bg',
    'wt_avail_available',
    'wt_avail_can_call',
    'wt_avail_reply_later',
    'wt_avail_do_not_disturb',
    'wt_star',
    'wt_glow',
    'wt_is_light',
  ];

  /// Formats an opaque `#RRGGBB` uppercase hex string (alpha stripped; native
  /// layers apply their own surface/glow opacity).
  static String toHexRgb(Color c) {
    final r = (c.r * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final g = (c.g * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    final b = (c.b * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    return '#${r.toUpperCase()}${g.toUpperCase()}${b.toUpperCase()}';
  }

  /// Returns all 24 `wt_*` keys derived from [preset].
  static Map<String, String> forPreset(AppThemePreset preset) {
    final tokens = AppTheme.tokensForPreset(preset);
    final mid = Color.lerp(tokens.backdropTop, tokens.backdropBottom, 0.5)!;
    final isLight = preset.isLight;

    return {
      'wt_bg_top': toHexRgb(tokens.backdropTop),
      'wt_bg_mid': toHexRgb(mid),
      'wt_bg_bottom': toHexRgb(tokens.backdropBottom),
      'wt_glass': toHexRgb(tokens.glassSurface),
      'wt_border': toHexRgb(tokens.glassBorder),
      'wt_text_primary': toHexRgb(tokens.textPrimary),
      'wt_text_secondary': toHexRgb(tokens.textSecondary),
      'wt_accent': toHexRgb(tokens.accent),
      'wt_on_accent': toHexRgb(tokens.onAccent),
      'wt_accent_on_surface': toHexRgb(tokens.accentOnSurface),
      'wt_heart': toHexRgb(isLight ? tokens.accent : tokens.accentOnSurface),
      'wt_halo_boy': toHexRgb(tokens.haloBoy),
      'wt_halo_girl': toHexRgb(tokens.haloGirl),
      'wt_bubble_bg': toHexRgb(tokens.sheetSurface),
      'wt_bubble_me': toHexRgb(tokens.available),
      'wt_bubble_partner': toHexRgb(tokens.accent),
      'wt_pill_bg': toHexRgb(tokens.pillSurface),
      'wt_avail_available': toHexRgb(tokens.available),
      'wt_avail_can_call': toHexRgb(tokens.canCall),
      'wt_avail_reply_later': toHexRgb(tokens.replyLater),
      'wt_avail_do_not_disturb': toHexRgb(tokens.doNotDisturb),
      'wt_star': isLight ? '' : toHexRgb(tokens.star),
      'wt_glow': toHexRgb(tokens.accent),
      'wt_is_light': isLight ? '1' : '0',
    };
  }
}
