import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
