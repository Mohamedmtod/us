import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:between_us/features/characters/data/outfit_recolor_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

(double, double, double) _rgbToHsl(double r, double g, double b) {
  final maxC = math.max(r, math.max(g, b));
  final minC = math.min(r, math.min(g, b));
  final l = (maxC + minC) / 2.0;
  if (maxC == minC) return (0.0, 0.0, l);
  final d = maxC - minC;
  final s = l > 0.5 ? d / (2.0 - maxC - minC) : d / (maxC + minC);
  double h;
  if (maxC == r) {
    h = ((g - b) / d + (g < b ? 6.0 : 0.0)) * 60.0;
  } else if (maxC == g) {
    h = ((b - r) / d + 2.0) * 60.0;
  } else {
    h = ((r - g) / d + 4.0) * 60.0;
  }
  return (h, s, l);
}

Uint8List _imageToRgbaBytes(img.Image image) {
  final bytes = Uint8List(image.width * image.height * 4);
  var i = 0;
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      final p = image.getPixel(x, y);
      bytes[i++] = p.r.toInt();
      bytes[i++] = p.g.toInt();
      bytes[i++] = p.b.toInt();
      bytes[i++] = p.a.toInt();
    }
  }
  return bytes;
}

void main() {
  late List<String> sceneKeys;

  setUpAll(() {
    final manifest =
        jsonDecode(File('assets/characters/manifest.json').readAsStringSync())
            as Map<String, dynamic>;
    sceneKeys = (manifest['scenes'] as List<dynamic>)
        .map((e) => (e as Map<String, dynamic>)['key'] as String)
        .toList();
  });

  group('Day 18 — Killer Outfit Recolor & Mask Completeness Suite', () {
    test('32-scene garment visibility matrix & no partial cutoff on hoodies/sweaters/skirts', () {
      expect(sceneKeys.length, 32);

      const boyNoPants = {
        'boy_coding_normal',
        'boy_at_work_normal',
        'together_studying',
      };
      const girlNoSkirt = {
        'girl_coding_normal',
        'girl_homework_normal',
        'girl_working_normal',
        'together_studying',
      };

      for (final key in sceneKeys) {
        final src =
            img.decodePng(File('assets/characters/rendered/$key.png').readAsBytesSync())!;
        final hasBoy = key.startsWith('boy_') || key.startsWith('together_');
        final hasGirl = key.startsWith('girl_') || key.startsWith('together_');
        final isTogether = key.startsWith('together_');
        final isSleeping = key.contains('sleeping');

        if (hasBoy) {
          expect(
            File('assets/characters/masks/${key}_boy_hoodie.png').existsSync(),
            isTrue,
            reason: '$key must have boy_hoodie mask',
          );
          final expectsPants = !isSleeping && !boyNoPants.contains(key);
          expect(
            File('assets/characters/masks/${key}_boy_pants.png').existsSync(),
            expectsPants,
            reason: '$key boy_pants presence mismatch (expected $expectsPants)',
          );

          // Verify hoodie completeness: unmasked pure-burgundy pixels must be < 8%.
          final hoodieMask = img.decodePng(
            File('assets/characters/masks/${key}_boy_hoodie.png')
                .readAsBytesSync(),
          )!;
          var maskedBurg = 0;
          var missedBurg = 0;
          for (var y = 0; y < src.height; y += 2) {
            for (var x = 0; x < src.width; x += 2) {
              if (isTogether) {
                final nx = x / src.width;
                if (key == 'together_sad' && nx > 0.54) continue;
                if (key != 'together_sad' && nx > 0.62) continue;
              }
              final p = src.getPixel(x, y);
              if (p.a < 210) continue;
              final hsl = _rgbToHsl(p.r / 255.0, p.g / 255.0, p.b / 255.0);
              final isBurgundy = (hsl.$1 >= 325.0 || hsl.$1 <= 10.5) &&
                  hsl.$2 >= 0.24 &&
                  hsl.$3 >= 0.12 &&
                  hsl.$3 <= 0.52;
              if (!isBurgundy) continue;
              if (hoodieMask.getPixel(x, y).a > 128) {
                maskedBurg++;
              } else {
                missedBurg++;
              }
            }
          }
          final totalBurg = maskedBurg + missedBurg;
          final missedPct = totalBurg == 0 ? 0.0 : (missedBurg / totalBurg) * 100.0;
          final maxMissedPct = key == 'together_sleeping' ? 13.0 : 8.0;
          expect(
            missedPct,
            lessThan(maxMissedPct),
            reason:
                '$key boy_hoodie missed $missedBurg/$totalBurg burgundy pixels (${missedPct.toStringAsFixed(1)}%)',
          );
        }

        if (hasGirl) {
          expect(
            File('assets/characters/masks/${key}_girl_hijab.png').existsSync(),
            isTrue,
            reason: '$key must have girl_hijab mask',
          );
          expect(
            File('assets/characters/masks/${key}_girl_top.png').existsSync(),
            isTrue,
            reason: '$key must have girl_top mask',
          );
          final expectsSkirt = !isSleeping && !girlNoSkirt.contains(key);
          expect(
            File('assets/characters/masks/${key}_girl_skirt.png').existsSync(),
            expectsSkirt,
            reason: '$key girl_skirt presence mismatch (expected $expectsSkirt)',
          );
        }
      }

      // Specific regression: girl_relaxing_happy bottom ribbed hem must be masked (y > 420)
      // and laptop glow (x > 315, y < 305) must NOT be masked.
      final relaxTop = img.decodePng(
        File('assets/characters/masks/girl_relaxing_happy_girl_top.png')
            .readAsBytesSync(),
      )!;
      var leftSleevePx = 0;
      var bottomHemPx = 0;
      var laptopGlowPx = 0;
      for (var y = 0; y < relaxTop.height; y++) {
        for (var x = 0; x < relaxTop.width; x++) {
          if (relaxTop.getPixel(x, y).a <= 128) continue;
          if (x < (relaxTop.width * 0.25).round()) leftSleevePx++;
          if (y > 420) bottomHemPx++;
          if (x > 315 && y < 305) laptopGlowPx++;
        }
      }
      expect(
        leftSleevePx,
        greaterThan(500),
        reason: 'girl_relaxing_happy left sweater sleeve must be included in girl_top mask',
      );
      expect(
        bottomHemPx,
        greaterThan(350),
        reason: 'girl_relaxing_happy bottom ribbed hem must be included in girl_top mask',
      );
      expect(
        laptopGlowPx,
        0,
        reason: 'girl_relaxing_happy laptop screen glow must not bleed into girl_top mask',
      );

      // Specific regression: floating hearts must not be included in girl_hijab masks.
      final heartBoxes = <String, (double x0, double y0, double x1, double y1)>{
        'together_kiss_cheek_girl': (0.82, 0.10, 1.00, 0.41),
        'together_kiss_head_girl': (0.52, 0.10, 0.61, 0.185),
        'together_studying': (0.50, 0.18, 0.59, 0.30),
        'together_kiss_cheek': (0.80, 0.22, 0.94, 0.38),
      };
      for (final entry in heartBoxes.entries) {
        final kissKey = entry.key;
        final box = entry.value;
        final hijabMask = img.decodePng(
          File('assets/characters/masks/${kissKey}_girl_hijab.png')
              .readAsBytesSync(),
        )!;
        var floatingHeartPx = 0;
        for (var y = (hijabMask.height * box.$2).round();
            y < (hijabMask.height * box.$4).round();
            y++) {
          for (var x = (hijabMask.width * box.$1).round();
              x < (hijabMask.width * box.$3).round();
              x++) {
            if (hijabMask.getPixel(x, y).a > 128) floatingHeartPx++;
          }
        }
        expect(
          floatingHeartPx,
          0,
          reason: '$kissKey girl_hijab must not mask floating hearts',
        );
      }
    });

    test('zero cross-garment overlap across all 32 scenes', () {
      const pieces = [
        'boy_hoodie',
        'boy_pants',
        'girl_hijab',
        'girl_top',
        'girl_skirt',
      ];
      for (final key in sceneKeys) {
        final masks = <img.Image>[];
        for (final piece in pieces) {
          final file = File('assets/characters/masks/${key}_$piece.png');
          if (file.existsSync()) {
            masks.add(img.decodePng(file.readAsBytesSync())!);
          }
        }
        if (masks.length < 2) continue;
        final w = masks.first.width;
        final h = masks.first.height;
        var overlapPx = 0;
        for (var y = 0; y < h; y++) {
          for (var x = 0; x < w; x++) {
            var count = 0;
            for (final m in masks) {
              if (m.getPixel(x, y).a > 128) count++;
            }
            if (count > 1) overlapPx++;
          }
        }
        expect(
          overlapPx,
          0,
          reason: '$key has $overlapPx overlapping pixels between garment masks',
        );
      }
    });

    test('byte-for-byte Flutter and Android mask directory parity', () {
      final flutterFiles = Directory('assets/characters/masks')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.png'))
          .toList();
      final androidFiles = Directory('android/app/src/main/assets/masks')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.png'))
          .toList();

      final flutterNames =
          flutterFiles.map((f) => f.uri.pathSegments.last).toSet();
      final androidNames =
          androidFiles.map((f) => f.uri.pathSegments.last).toSet();
      expect(androidNames, equals(flutterNames));

      for (final f in flutterFiles) {
        final name = f.uri.pathSegments.last;
        final a = File('android/app/src/main/assets/masks/$name');
        expect(
          a.readAsBytesSync(),
          equals(f.readAsBytesSync()),
          reason: 'Mask $name differs between Flutter and Android assets',
        );
      }
    });

    test('zero transparent-pixel overlap & exterior prop bleed regressions', () {
      const pieces = [
        'boy_hoodie',
        'boy_pants',
        'girl_hijab',
        'girl_top',
        'girl_skirt',
      ];
      for (final key in sceneKeys) {
        final src = img.decodePng(
          File('assets/characters/rendered/$key.png').readAsBytesSync(),
        )!;
        for (final piece in pieces) {
          final file = File('assets/characters/masks/${key}_$piece.png');
          if (!file.existsSync()) continue;
          final mask = img.decodePng(file.readAsBytesSync())!;
          var transOverlap = 0;
          for (var y = 0; y < src.height; y++) {
            for (var x = 0; x < src.width; x++) {
              if (mask.getPixel(x, y).a > 128 && src.getPixel(x, y).a < 120) {
                transOverlap++;
              }
            }
          }
          expect(
            transOverlap,
            0,
            reason: '${key}_$piece overlaps $transOverlap transparent pixels',
          );
        }
      }

      int countInBox(String maskFile, int x0, int y0, int x1, int y1) {
        final m = img.decodePng(
          File('assets/characters/masks/$maskFile').readAsBytesSync(),
        )!;
        var count = 0;
        for (var y = y0; y <= y1; y++) {
          for (var x = x0; x <= x1; x++) {
            if (m.getPixel(x, y).a > 128) count++;
          }
        }
        return count;
      }

      expect(countInBox('boy_relaxing_happy_boy_pants.png', 321, 0, 511, 511), 0);
      expect(countInBox('girl_studying_normal_girl_skirt.png', 0, 0, 511, 309), 0);
      expect(countInBox('girl_studying_missing_you_girl_hijab.png', 291, 251, 511, 511), 0);
      expect(countInBox('girl_break_sad_girl_hijab.png', 220, 275, 275, 335), 0);
    });

    test('no large trapped pure-white background holes in cleaned scenes', () {
      const cleanedKeys = [
        'boy_studying_normal',
        'together_kiss_head_girl',
        'boy_sleeping_calm',
        'girl_studying_normal',
        'girl_studying_missing_you',
        'together_kiss_cheek_girl',
      ];
      for (final key in cleanedKeys) {
        final src = img.decodePng(
          File('assets/characters/rendered/$key.png').readAsBytesSync(),
        )!;
        var whitePx = 0;
        for (var y = 0; y < src.height; y++) {
          for (var x = 0; x < src.width; x++) {
            final p = src.getPixel(x, y);
            if (p.a >= 200 && p.r >= 245 && p.g >= 245 && p.b >= 245) {
              whitePx++;
            }
          }
        }
        expect(
          whitePx,
          lessThan(550),
          reason: '$key still has $whitePx near-white opaque pixels',
        );
      }
    });

    test('extreme color spectrum recolor stress test on real rendered PNG buffers', () {
      final extremeTargets = <Color>[
        const Color(0xFF111111), // Pure Black
        const Color(0xFFF8F8F8), // Pure White
        const Color(0xFF808080), // Neutral Gray
        const Color(0xFFE53935), // Vivid Red
        const Color(0xFF1F6F5B), // Emerald
        const Color(0xFF1E40AF), // Royal Blue
        const Color(0xFFF4B8D0), // Pastel Pink
      ];

      for (final testCase in [
        ('boy_at_work_normal', 'boy_hoodie'),
        ('girl_relaxing_happy', 'girl_top'),
        ('together_im_here', 'boy_hoodie'),
        ('together_kiss_cheek_girl', 'girl_skirt'),
      ]) {
        final sceneKey = testCase.$1;
        final piece = testCase.$2;
        final src = img.decodePng(
          File('assets/characters/rendered/$sceneKey.png').readAsBytesSync(),
        )!;
        final mask = img.decodePng(
          File('assets/characters/masks/${sceneKey}_$piece.png')
              .readAsBytesSync(),
        )!;
        final srcRgba = _imageToRgbaBytes(src);
        final maskRgba = _imageToRgbaBytes(mask);

        for (final target in extremeTargets) {
          final out = recolorRawRgbaBytes(
            srcRgba: srcRgba,
            masksToTargets: {maskRgba: target},
          );
          var unmaskedChanged = 0;
          final luminances = <double>{};
          for (var i = 0; i < srcRgba.length; i += 4) {
            final maskA = maskRgba[i + 3];
            if (maskA <= 2) {
              if (out[i] != srcRgba[i] ||
                  out[i + 1] != srcRgba[i + 1] ||
                  out[i + 2] != srcRgba[i + 2] ||
                  out[i + 3] != srcRgba[i + 3]) {
                unmaskedChanged++;
              }
            } else if (maskA > 200 && out[i + 3] > 200) {
              final hsl = _rgbToHsl(
                out[i] / 255.0,
                out[i + 1] / 255.0,
                out[i + 2] / 255.0,
              );
              luminances.add((hsl.$3 * 100).roundToDouble());
            }
          }
          expect(
            unmaskedChanged,
            0,
            reason: '$sceneKey/$piece altered $unmaskedChanged unmasked pixels for $target',
          );
          expect(
            luminances.length,
            greaterThan(3),
            reason: '$sceneKey/$piece folds collapsed to flat fill for $target',
          );
        }
      }
    });

    test('Android BetweenUsWidgetHelper.kt uses HSL parity (no Color.colorToHSV)', () {
      final kt = File(
        'android/app/src/main/kotlin/com/betweenus/between_us/widget/BetweenUsWidgetHelper.kt',
      ).readAsStringSync();
      expect(kt, contains('private fun rgbToHsl'));
      expect(kt, contains('private fun hslToRgb'));
      expect(kt, isNot(contains('Color.colorToHSV')));
      expect(kt, isNot(contains('Color.HSVToColor')));
    });
  });
}
