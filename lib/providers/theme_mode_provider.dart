import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-level appearance presets (6 Night / 5 Daylight, ADR-ENV-26 & ADR-ENV-27).
///
/// [diagnosticsCode] is strictly `<= 10` characters to satisfy the
/// `app_error_logs.theme` database constraint.
enum AppThemePreset {
  dark('dark', isLight: false, diagnosticsCode: 'dark'),
  modernTwilight('modern_twilight', isLight: false, diagnosticsCode: 'twilight'),
  royalNavy('royal_navy', isLight: false, diagnosticsCode: 'royal'),
  oceanNight('ocean_night', isLight: false, diagnosticsCode: 'ocean'),
  velvetRose('velvet_rose', isLight: false, diagnosticsCode: 'rose'),
  mochaNight('mocha_night', isLight: false, diagnosticsCode: 'mocha'),
  azureBreeze('azure_breeze', isLight: true, diagnosticsCode: 'azure'),
  light('light', isLight: true, diagnosticsCode: 'light'),
  warmIvory('warm_ivory', isLight: true, diagnosticsCode: 'ivory'),
  sageMorning('sage_morning', isLight: true, diagnosticsCode: 'sage'),
  peachGlow('peach_glow', isLight: true, diagnosticsCode: 'peach');

  const AppThemePreset(
    this.id, {
    required this.isLight,
    required this.diagnosticsCode,
  });

  final String id;
  final bool isLight;
  final String diagnosticsCode;

  static AppThemePreset fromId(String? value) {
    for (final preset in AppThemePreset.values) {
      if (preset.id == value) return preset;
    }
    return AppThemePreset.modernTwilight;
  }
}

/// Persisted theme preset notifier — single source of truth for appearance.
class ThemePresetNotifier extends StateNotifier<AppThemePreset> {
  ThemePresetNotifier([super.initial = AppThemePreset.modernTwilight]);

  static const prefsKey = 'between_us_theme_preset';

  /// Loads the saved preset, migrating once from the legacy `theme_mode` key.
  static Future<AppThemePreset> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(prefsKey);
      if (saved != null) {
        return AppThemePreset.fromId(saved);
      }
      if (prefs.getString(ThemeModeNotifier.prefsKey) == 'light') {
        await prefs.setString(prefsKey, AppThemePreset.light.id);
        return AppThemePreset.light;
      }
      return AppThemePreset.modernTwilight;
    } catch (_) {
      return AppThemePreset.modernTwilight;
    }
  }

  Future<void> setPreset(AppThemePreset preset) async {
    state = preset;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefsKey, preset.id);
    } catch (_) {
      // Persistence is best-effort; the in-memory choice still applies.
    }
  }
}

final themePresetProvider =
    StateNotifierProvider<ThemePresetNotifier, AppThemePreset>(
  (ref) => ThemePresetNotifier(),
);

/// App-level Starry Twilight appearance (Dark default, Light optional),
/// persisted in `shared_preferences` so it survives app restarts.
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier([super.initial = ThemeMode.dark]);

  static const prefsKey = 'between_us_theme_mode';

  /// Reads the saved mode; anything missing/unknown falls back to Dark.
  static Future<ThemeMode> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(prefsKey) == 'light'
          ? ThemeMode.light
          : ThemeMode.dark;
    } catch (_) {
      return ThemeMode.dark;
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    final next = mode == ThemeMode.light ? ThemeMode.light : ThemeMode.dark;
    state = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefsKey, next == ThemeMode.light ? 'light' : 'dark');
    } catch (_) {
      // Persistence is best-effort; the in-memory choice still applies.
    }
  }
}

final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(),
);
