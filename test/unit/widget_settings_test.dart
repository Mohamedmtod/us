import 'package:between_us/features/widget_sync/data/widget_settings.dart';
import 'package:between_us/providers/theme_mode_provider.dart';
import 'package:between_us/providers/widget_settings_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('WidgetSettings & persistence (ADR-ENV-28)', () {
    test('followAppTheme defaults to true and resolves app preset', () {
      const s = WidgetSettings();
      expect(s.followAppTheme, isTrue);
      expect(s.resolveTheme(AppThemePreset.royalNavy), AppThemePreset.royalNavy);
      expect(s.resolveTheme(AppThemePreset.peachGlow), AppThemePreset.peachGlow);
    });

    test('custom override applies only when followAppTheme is false', () {
      const s = WidgetSettings(
        followAppTheme: false,
        customTheme: AppThemePreset.velvetRose,
      );
      expect(s.resolveTheme(AppThemePreset.azureBreeze), AppThemePreset.velvetRose);
      final keys = s.toPayloadKeys(AppThemePreset.azureBreeze);
      expect(keys['widget_theme_id'], 'velvet_rose');
      expect(keys['widget_theme_mode'], 'custom');
      expect(keys['widget_theme_override'], 'velvet_rose');
    });

    test('persists and reloads all toggles from SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final notifier = WidgetSettingsNotifier();
      const next = WidgetSettings(
        followAppTheme: false,
        customTheme: AppThemePreset.mochaNight,
        showNoteBubble: false,
        showAvailability: true,
        showLabels: false,
        showSyncTime: false,
        animEnabled: false,
      );
      await notifier.update(next);
      final reloaded = await WidgetSettingsNotifier.load();
      expect(reloaded, next);
      final keys = reloaded.toPayloadKeys(AppThemePreset.dark);
      expect(keys['widget_show_note'], '0');
      expect(keys['widget_show_availability'], '1');
      expect(keys['widget_show_labels'], '0');
      expect(keys['widget_show_sync'], '0');
      expect(keys['widget_anim_enabled'], '0');
    });
  });
}
