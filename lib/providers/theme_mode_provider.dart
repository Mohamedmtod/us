import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App-level appearance presets (Dark default, Light, or Modern Twilight).
enum AppThemePreset {
  dark('dark'),
  light('light'),
  modernTwilight('modern_twilight');

  const AppThemePreset(this.id);
  final String id;

  static AppThemePreset fromId(String? value) {
    switch (value) {
      case 'light':
        return AppThemePreset.light;
      case 'modern_twilight':
        return AppThemePreset.modernTwilight;
      default:
        return AppThemePreset.dark;
    }
  }
}

/// Persisted theme preset notifier (supports Dark, Light, and Modern Twilight).
class ThemePresetNotifier extends StateNotifier<AppThemePreset> {
  ThemePresetNotifier([super.initial = AppThemePreset.dark]);

  static const prefsKey = 'between_us_theme_preset';

  static Future<AppThemePreset> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(prefsKey);
      if (saved != null) {
        return AppThemePreset.fromId(saved);
      }
      if (prefs.getString(ThemeModeNotifier.prefsKey) == 'light') {
        return AppThemePreset.light;
      }
      return AppThemePreset.dark;
    } catch (_) {
      return AppThemePreset.dark;
    }
  }

  Future<void> setPreset(AppThemePreset preset) async {
    state = preset;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefsKey, preset.id);
      await prefs.setString(
        ThemeModeNotifier.prefsKey,
        preset == AppThemePreset.light ? 'light' : 'dark',
      );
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
