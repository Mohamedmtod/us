import 'dart:io';

import 'package:between_us/core/theme/app_icons.dart';
import 'package:between_us/core/theme/starry_tokens.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/providers/theme_mode_provider.dart';
import 'package:between_us/shared/animations/day_night_ambience.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG contrast ratio between two opaque colors.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Composites [fg] (with its alpha) over opaque [bg].
Color over(Color fg, Color bg) => Color.alphaBlend(fg, bg);

List<File> _sources() {
  return Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) {
        final p = f.path.replaceAll('\\', '/');
        return !p.contains('/core/theme/') && !p.contains('/core/localization/');
      })
      .toList();
}

/// Every ambience backdrop color for a brightness/tokens (all phases, both stops).
List<Color> _backdrops(Brightness brightness, {StarryTokens? tokens}) {
  final set = <Color>{};
  for (final hour in [6, 13, 18, 22]) {
    set.addAll(
      DayNightAmbience.resolve(
        DateTime(2026, 12, 1, hour),
        brightness: brightness,
        tokens: tokens,
      ).colors,
    );
  }
  return set.toList();
}

/// Shortest angular hue separation in degrees [0, 180].
double hueDelta(Color a, Color b) {
  final ha = HSLColor.fromColor(a).hue;
  final hb = HSLColor.fromColor(b).hue;
  final diff = (ha - hb).abs();
  return diff > 180 ? 360 - diff : diff;
}

void main() {
  group('test helpers are not vacuous', () {
    test('contrast() matches known WCAG values', () {
      expect(contrast(Colors.white, Colors.black), closeTo(21, 0.01));
      expect(contrast(Colors.white, Colors.white), closeTo(1, 0.001));
      // #777777 on white is the classic ~4.48:1 (just under AA for text).
      expect(contrast(const Color(0xFF777777), Colors.white), closeTo(4.48, 0.05));
      expect(contrast(const Color(0xFF767676), Colors.white), greaterThan(4.5));
    });

    test('over() composites alpha', () {
      final half = over(const Color(0x80FFFFFF), Colors.black);
      expect(half.r, closeTo(0.5, 0.01));
    });

    test('guard regexes flag violations', () {
      final color = RegExp(r'AppColors\.|Color\(0x|Colors\.(?!transparent)\w+');
      expect(color.hasMatch('color: AppColors.calmTeal'), isTrue);
      expect(color.hasMatch('color: Color(0xFFABCDEF)'), isTrue);
      expect(color.hasMatch('color: Colors.red'), isTrue);
      expect(color.hasMatch('color: Colors.transparent'), isFalse);
      final spacing = RegExp(r'SizedBox\((?:height|width): *(\d+)');
      expect(spacing.firstMatch('SizedBox(height: 14)')!.group(1), '14');
    });

    test('ambience resolves distinct tinted backdrops per phase', () {
      final dark = _backdrops(Brightness.dark);
      final light = _backdrops(Brightness.light);
      expect(dark.length, greaterThanOrEqualTo(5));
      expect(light.length, greaterThanOrEqualTo(5));
      expect(dark.toSet().intersection(light.toSet()), isEmpty);
    });
  });

  group('design-system guards (no screen-level styling drift)', () {
    test('no hardcoded or palette colors outside core/theme', () {
      final offenders = <String>[];
      final pattern = RegExp(r'AppColors\.|Color\(0x|Colors\.(?!transparent)\w+');
      for (final file in _sources()) {
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          if (pattern.hasMatch(lines[i]) && !lines[i].trimLeft().startsWith('//')) {
            offenders.add('${file.path}:${i + 1}: ${lines[i].trim()}');
          }
        }
      }
      expect(offenders, isEmpty, reason: offenders.join('\n'));
    });

    test('spacing literals stay on the 8/12/16/24 scale', () {
      const allowed = {0, 8, 12, 16, 24, 32, 40, 48};
      final numbers = RegExp(r'(?<![\w.])(\d+)(?![\w.])');
      final calls = RegExp(
        r'EdgeInsets(?:Directional)?\.(?:all|symmetric|only|fromLTRB)\(([^)]*)\)'
        r'|SizedBox\((?:height|width): *(\d+)'
        r'|(?:runSpacing|spacing): *(\d+)',
      );
      final offenders = <String>[];
      for (final file in _sources()) {
        final text = file.readAsStringSync();
        for (final m in calls.allMatches(text)) {
          final args = m.group(1) ?? m.group(2) ?? m.group(3) ?? '';
          for (final n in numbers.allMatches(args)) {
            final v = int.parse(n.group(1)!);
            if (!allowed.contains(v)) {
              final line = '\n'.allMatches(text.substring(0, m.start)).length + 1;
              offenders.add('${file.path}:$line uses $v in ${m.group(0)}');
            }
          }
        }
      }
      expect(offenders, isEmpty, reason: offenders.join('\n'));
    });

    test('corner radii are 16 (or the pill token)', () {
      final radius = RegExp(r'(?:Border)?Radius\.circular\((\d+)\)');
      final offenders = <String>[];
      for (final file in _sources()) {
        final text = file.readAsStringSync();
        for (final m in radius.allMatches(text)) {
          if (int.parse(m.group(1)!) != 16) {
            final line = '\n'.allMatches(text.substring(0, m.start)).length + 1;
            offenders.add('${file.path}:$line ${m.group(0)}');
          }
        }
      }
      expect(offenders, isEmpty, reason: offenders.join('\n'));
    });

    test('no raw Icons.* outside core/theme (ADR-ENV-26)', () {
      final offenders = <String>[];
      final pattern = RegExp(r'\bIcons\.');
      for (final file in _sources()) {
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final line = lines[i].trimLeft();
          if (pattern.hasMatch(line) && !line.startsWith('//')) {
            offenders.add('${file.path}:${i + 1}: $line');
          }
        }
      }
      expect(offenders, isEmpty, reason: offenders.join('\n'));
    });

    test('AppIcons sets matchTextDirection explicitly for RTL safety', () {
      // Only directional icons should mirror in RTL.
      expect(AppIcons.arrowBack.matchTextDirection, isTrue);
      expect(AppIcons.chevron.matchTextDirection, isTrue);
      expect(AppIcons.send.matchTextDirection, isTrue);
      expect(AppIcons.skipNext.matchTextDirection, isTrue);
      expect(AppIcons.signOut.matchTextDirection, isTrue);

      // Non-directional icons must stay unmirrored under Arabic RTL.
      expect(AppIcons.person.matchTextDirection, isFalse);
      expect(AppIcons.settings.matchTextDirection, isFalse);
      expect(AppIcons.sparkles.matchTextDirection, isFalse);
      expect(AppIcons.heart.matchTextDirection, isFalse);
      expect(AppIcons.delete.matchTextDirection, isFalse);
      expect(AppIcons.edit.matchTextDirection, isFalse);
    });

    test('themes expose tokens and 48dp / 16px controls', () {
      for (final theme in [AppTheme.dark(), AppTheme.light()]) {
        expect(theme.extension<StarryTokens>(), isNotNull);
        final filled = theme.filledButtonTheme.style!;
        expect(filled.minimumSize!.resolve({})!.height, kMinTouchTarget);
        final outlined = theme.outlinedButtonTheme.style!;
        expect(outlined.minimumSize!.resolve({})!.height, kMinTouchTarget);
        final shape = filled.shape!.resolve({}) as RoundedRectangleBorder;
        expect(shape.borderRadius, BorderRadius.circular(AppRadius.control));
        final card = theme.cardTheme.shape as RoundedRectangleBorder;
        expect(card.borderRadius, BorderRadius.circular(AppRadius.control));
        expect((card.side).width, 1);
        expect(theme.cardTheme.elevation, 0);
      }
    });
  });

  group('theme preset diagnostics & hue separation (ADR-ENV-26)', () {
    test('all 6 presets have unique diagnosticsCode <= 10 chars', () {
      final codes = AppThemePreset.values.map((p) => p.diagnosticsCode).toList();
      expect(codes.length, 6);
      expect(codes.toSet().length, 6);
      for (final code in codes) {
        expect(code.length, lessThanOrEqualTo(10), reason: 'code=$code');
      }
    });

    test('accent and doNotDisturb dots are hue-separated by >= 25 degrees', () {
      for (final preset in AppThemePreset.values) {
        final tokens = AppTheme.tokensForPreset(preset);
        final delta = hueDelta(tokens.accent, tokens.doNotDisturb);
        expect(
          delta,
          greaterThanOrEqualTo(25.0),
          reason: '${preset.id}: accent vs doNotDisturb Δh=$delta°',
        );
      }
    });
  });

  for (final mode in [
    (name: 'dark', brightness: Brightness.dark, tokens: StarryTokens.dark, theme: AppTheme.dark()),
    (name: 'modernTwilight', brightness: Brightness.dark, tokens: StarryTokens.modernTwilight, theme: AppTheme.modernTwilight()),
    (name: 'velvetRose', brightness: Brightness.dark, tokens: StarryTokens.velvetRose, theme: AppTheme.velvetRose()),
    (name: 'light', brightness: Brightness.light, tokens: StarryTokens.light, theme: AppTheme.light()),
    (name: 'warmIvory', brightness: Brightness.light, tokens: StarryTokens.warmIvory, theme: AppTheme.warmIvory()),
    (name: 'sageMorning', brightness: Brightness.light, tokens: StarryTokens.sageMorning, theme: AppTheme.sageMorning()),
  ]) {
    final brightness = mode.brightness;
    final tokens = mode.tokens;
    final theme = mode.theme;

    group('measured contrast (${mode.name})', () {
      final backdrops = _backdrops(brightness, tokens: tokens);

      test('text on glass surfaces over every ambience backdrop >= 4.5:1', () {
        for (final bg in backdrops) {
          final glass = over(tokens.glassSurface, bg);
          final strong = over(tokens.glassSurfaceStrong, bg);
          for (final surface in [glass, strong]) {
            for (final (name, fg) in [
              ('textPrimary', tokens.textPrimary),
              ('textSecondary', tokens.textSecondary),
              ('accentOnSurface', tokens.accentOnSurface),
            ]) {
              expect(
                contrast(fg, surface),
                greaterThanOrEqualTo(4.5),
                reason: '$name on surface over $bg',
              );
            }
          }
        }
      });

      test('text placed directly on the ambience backdrop >= 4.5:1', () {
        for (final bg in backdrops) {
          expect(contrast(tokens.textPrimary, bg), greaterThanOrEqualTo(4.5));
          expect(contrast(tokens.textSecondary, bg), greaterThanOrEqualTo(4.5));
          expect(
            contrast(tokens.accentOnSurface, bg),
            greaterThanOrEqualTo(4.5),
            reason: 'accent text on backdrop $bg',
          );
        }
      });

      test('button label on the accent fill >= 4.5:1', () {
        expect(contrast(tokens.onAccent, tokens.accent), greaterThanOrEqualTo(4.5));
      });

      test('error text on the error surface >= 4.5:1', () {
        expect(
          contrast(tokens.errorText, tokens.errorSurface),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('availability pill: label >= 4.5:1, status dot >= 3:1', () {
        for (final bg in backdrops) {
          final card = over(tokens.glassSurface, bg);
          final pill = over(tokens.pillSurface, card);
          expect(contrast(tokens.textPrimary, pill), greaterThanOrEqualTo(4.5));
          for (final dot in [
            tokens.available,
            tokens.canCall,
            tokens.replyLater,
            tokens.doNotDisturb,
          ]) {
            expect(
              contrast(dot, pill),
              greaterThanOrEqualTo(3.0),
              reason: 'dot $dot on pill over $bg',
            );
          }
        }
      });

      test('interactive control borders and focus ring >= 3:1', () {
        for (final bg in backdrops) {
          final card = over(tokens.glassSurface, bg);
          final fill = over(theme.inputDecorationTheme.fillColor!, card);
          for (final surface in [card, fill]) {
            expect(
              contrast(over(tokens.controlBorder, surface), surface),
              greaterThanOrEqualTo(3.0),
              reason: 'control border on $surface',
            );
          }
          expect(
            contrast(tokens.accentOnSurface, fill),
            greaterThanOrEqualTo(3.0),
            reason: 'focus ring',
          );
          expect(
            contrast(tokens.textSecondary, fill),
            greaterThanOrEqualTo(4.5),
            reason: 'hint/label text on input fill',
          );
          // Selected chip/card border (accent) vs the surface it sits on.
          expect(
            contrast(tokens.accent, card),
            greaterThanOrEqualTo(3.0),
            reason: 'selected outline',
          );
        }
      });
    });
  }
}
