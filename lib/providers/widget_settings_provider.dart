import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/widget_sync/data/widget_settings.dart';
import 'theme_mode_provider.dart';

/// Persisted [WidgetSettings] notifier (ADR-ENV-28).
class WidgetSettingsNotifier extends StateNotifier<WidgetSettings> {
  WidgetSettingsNotifier([super.initial = const WidgetSettings()]);

  static const prefsKey = 'between_us_widget_settings';

  static Future<WidgetSettings> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(prefsKey);
      if (raw == null || raw.isEmpty) return const WidgetSettings();
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return WidgetSettings.fromJson(map);
    } catch (_) {
      return const WidgetSettings();
    }
  }

  Future<void> update(WidgetSettings next) async {
    state = next;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefsKey, jsonEncode(next.toJson()));
    } catch (_) {
      // Persistence is best-effort; in-memory choice still syncs immediately.
    }
  }
}

final widgetSettingsProvider =
    StateNotifierProvider<WidgetSettingsNotifier, WidgetSettings>(
  (ref) => WidgetSettingsNotifier(),
);

/// Effective theme currently applied to the home-screen widget.
final widgetEffectiveThemeProvider = Provider<AppThemePreset>((ref) {
  final appPreset = ref.watch(themePresetProvider);
  final settings = ref.watch(widgetSettingsProvider);
  return settings.resolveTheme(appPreset);
});
