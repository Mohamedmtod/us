import 'package:between_us/features/widget_sync/data/widget_theme_palette.dart';
import 'package:between_us/providers/theme_mode_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WidgetThemePalette (ADR-ENV-28)', () {
    final hexPattern = RegExp(r'^#[0-9A-F]{6}$');

    test('produces all 24 valid keys for every one of the 11 themes', () {
      for (final preset in AppThemePreset.values) {
        final palette = WidgetThemePalette.forPreset(preset);
        expect(
          palette.keys,
          unorderedEquals(WidgetThemePalette.paletteKeys),
          reason: 'preset=${preset.id}',
        );
        for (final entry in palette.entries) {
          if (entry.key == 'wt_is_light') {
            expect(entry.value, preset.isLight ? '1' : '0');
          } else if (entry.key == 'wt_star' && preset.isLight) {
            expect(entry.value, '', reason: 'Light theme must hide stars');
          } else {
            expect(
              hexPattern.hasMatch(entry.value),
              isTrue,
              reason: '${preset.id}.${entry.key}=${entry.value}',
            );
          }
        }
      }
    });

    test('all 6 Night themes enable stars and all 5 Daylight themes hide stars', () {
      final night = AppThemePreset.values.where((p) => !p.isLight).toList();
      final light = AppThemePreset.values.where((p) => p.isLight).toList();
      expect(night.length, 6);
      expect(light.length, 5);
      for (final p in night) {
        expect(WidgetThemePalette.forPreset(p)['wt_star'], isNotEmpty);
        expect(WidgetThemePalette.forPreset(p)['wt_is_light'], '0');
      }
      for (final p in light) {
        expect(WidgetThemePalette.forPreset(p)['wt_star'], isEmpty);
        expect(WidgetThemePalette.forPreset(p)['wt_is_light'], '1');
      }
    });
  });
}
