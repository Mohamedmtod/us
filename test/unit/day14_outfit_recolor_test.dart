import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:between_us/core/theme/outfit_palette.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/features/characters/data/outfit_recolor_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

double _measureMaskSkinHairBleedPct(img.Image src, img.Image mask) {
  var fg = 0;
  var bleed = 0;
  for (var y = 0; y < src.height; y++) {
    for (var x = 0; x < src.width; x++) {
      if (mask.getPixel(x, y).a < 128) continue;
      fg++;
      final p = src.getPixel(x, y);
      final r = p.r / 255.0;
      final g = p.g / 255.0;
      final b = p.b / 255.0;
      final maxC = math.max(r, math.max(g, b));
      final minC = math.min(r, math.min(g, b));
      final lum = (maxC + minC) / 2.0;
      double sat = 0.0;
      double hue = 0.0;
      if (maxC != minC) {
        final d = maxC - minC;
        sat = lum > 0.5 ? d / (2.0 - maxC - minC) : d / (maxC + minC);
        if (maxC == r) {
          hue = ((g - b) / d + (g < b ? 6.0 : 0.0)) * 60.0;
        } else if (maxC == g) {
          hue = ((b - r) / d + 2.0) * 60.0;
        } else {
          hue = ((r - g) / d + 4.0) * 60.0;
        }
      }
      final isSkin = hue >= 11.0 &&
          hue <= 45.0 &&
          sat >= 0.18 &&
          sat <= 0.66 &&
          lum >= 0.42 &&
          lum <= 0.79;
      final isDarkHair = lum < 0.08 || (lum < 0.20 && sat < 0.20);
      if (isSkin || isDarkHair) bleed++;
    }
  }
  return fg == 0 ? 0.0 : (bleed / fg) * 100.0;
}

int _countMaskFg(img.Image mask) {
  var c = 0;
  for (var y = 0; y < mask.height; y++) {
    for (var x = 0; x < mask.width; x++) {
      if (mask.getPixel(x, y).a > 128) c++;
    }
  }
  return c;
}

void main() {
  group('Day 14 — Zero-bleed outfit masks & HEX validation', () {
    test('normalizeHexColor & OutfitPalette.parseColor validate strict #RRGGBB', () {
      expect(normalizeHexColor('1f6f5b'), '#1F6F5B');
      expect(normalizeHexColor('#aBcDeF'), '#ABCDEF');
      expect(normalizeHexColor('bad'), isNull);
      expect(normalizeHexColor('#12345'), isNull);
      expect(OutfitPalette.parseColor('#1F6F5B'), const Color(0xFF1F6F5B));
    });

    test('recolorRawRgbaBytes preserves 100% of pixels outside garment mask', () {
      // 4 pixels: px0 & px1 = skin outside mask, px2 & px3 = hoodie inside mask
      final src = Uint8List.fromList([
        232, 185, 148, 255, // skin
        40, 32, 30, 255, // dark hair
        113, 44, 59, 255, // hoodie #712C3B
        140, 62, 78, 255, // hoodie highlight
      ]);
      final mask = Uint8List.fromList([
        0, 0, 0, 0,
        0, 0, 0, 0,
        255, 255, 255, 255,
        255, 255, 255, 255,
      ]);

      final out = recolorRawRgbaBytes(
        srcRgba: src,
        masksToTargets: {mask: const Color(0xFF1F6F5B)},
      );

      // Skin and hair bytes outside mask remain bit-identical.
      for (var i = 0; i < 8; i++) {
        expect(out[i], src[i]);
      }
      // Hoodie pixels shift toward emerald green (G > R, G > B).
      expect(out[9], greaterThan(out[8]));
      expect(out[13], greaterThan(out[12]));
    });

    test('every core & gesture scene has Gate 0 verified masks (precision + recall) across Flutter and Android', () {
      final raw = File('assets/characters/manifest.json').readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final scenes = (decoded['scenes'] as List<dynamic>)
          .map((e) => (e as Map<String, dynamic>)['key'] as String)
          .toList();

      expect(scenes.length, greaterThanOrEqualTo(29));
      expect(
        scenes,
        containsAll(['boy_coding_normal', 'girl_coding_normal', 'girl_homework_normal']),
      );

      for (final key in scenes) {
        final src = img.decodePng(File('assets/characters/rendered/$key.png').readAsBytesSync())!;
        final hasBoy = key.startsWith('boy_') || key.startsWith('together_');
        final hasGirl = key.startsWith('girl_') || key.startsWith('together_');
        final isTogether = key.startsWith('together_');
        final minPx = isTogether ? 500 : 1000;

        void assertPieceMask(String piece) {
          final flutterFile = File('assets/characters/masks/${key}_$piece.png');
          final androidFile = File('android/app/src/main/assets/masks/${key}_$piece.png');
          expect(flutterFile.existsSync(), isTrue, reason: 'Missing Flutter $piece mask for $key');
          expect(androidFile.existsSync(), isTrue, reason: 'Missing Android $piece mask for $key');

          final mask = img.decodePng(flutterFile.readAsBytesSync())!;
          final fg = _countMaskFg(mask);
          expect(fg, greaterThanOrEqualTo(minPx), reason: 'Low recall on ${key}_$piece: ${fg}px < ${minPx}px');

          if (piece == 'girl_top') {
            var bleed = 0;
            final headCutY = switch (key) {
              'together_studying' => src.height * 0.54,
              'girl_studying_normal' => src.height * 0.35,
              'girl_studying_missing_you' => src.height * 0.34,
              _ when key.contains('sleeping') => 0.0,
              _ => src.height * 0.40,
            };
            for (var y = 0; y < src.height; y++) {
              for (var x = 0; x < src.width; x++) {
                if (mask.getPixel(x, y).a < 128) continue;
                if (y < headCutY) {
                  bleed++;
                  continue;
                }
                final p = src.getPixel(x, y);
                final r = p.r / 255.0, g = p.g / 255.0, b = p.b / 255.0;
                final maxC = math.max(r, math.max(g, b));
                final minC = math.min(r, math.min(g, b));
                final lum = (maxC + minC) / 2.0;
                double sat = 0.0, hue = 0.0;
                if (maxC != minC) {
                  final d = maxC - minC;
                  sat = lum > 0.5 ? d / (2.0 - maxC - minC) : d / (maxC + minC);
                  if (maxC == r) {
                    hue = ((g - b) / d + (g < b ? 6.0 : 0.0)) * 60.0;
                  } else if (maxC == g) {
                    hue = ((b - r) / d + 2.0) * 60.0;
                  } else {
                    hue = ((r - g) / d + 4.0) * 60.0;
                  }
                }
                final isPeachSkin = hue >= 8.0 && hue <= 32.0 && sat >= 0.68 && lum >= 0.42 && lum <= 0.80;
                final isDarkHair = lum < 0.08 || (lum < 0.20 && sat < 0.20);
                if (isPeachSkin || isDarkHair) bleed++;
              }
            }
            final pct = fg == 0 ? 0.0 : (bleed / fg) * 100.0;
            expect(pct, lessThanOrEqualTo(0.5), reason: 'High bleed on ${key}_$piece: $pct%');
          } else {
            final bleedPct = _measureMaskSkinHairBleedPct(src, mask);
            expect(bleedPct, lessThanOrEqualTo(0.5), reason: 'High bleed on ${key}_$piece: $bleedPct%');
          }
        }

        if (hasBoy) {
          assertPieceMask('boy_hoodie');
        }
        if (hasGirl) {
          assertPieceMask('girl_hijab');
          assertPieceMask('girl_top');
        }
      }

      // Full-body / pants & skirt scenes must also have genuine lower garment masks.
      for (final key in ['boy_base', 'boy_studying_normal', 'boy_relaxing_happy', 'together_hug']) {
        final m = img.decodePng(File('assets/characters/masks/${key}_boy_pants.png').readAsBytesSync())!;
        expect(_countMaskFg(m), greaterThanOrEqualTo(600), reason: 'Expected boy_pants coverage on $key');
      }
      for (final key in ['girl_base', 'girl_studying_normal', 'girl_break_sad', 'girl_relaxing_happy', 'together_kiss_cheek']) {
        final m = img.decodePng(File('assets/characters/masks/${key}_girl_skirt.png').readAsBytesSync())!;
        expect(_countMaskFg(m), greaterThanOrEqualTo(600), reason: 'Expected girl_skirt coverage on $key');
      }
    });

    test('chair, desk, cushion, and thought cloud stay unmasked while hijab includes crown and chest tail', () {
      int maskAlpha(String scene, String piece, double fx, double fy) {
        final m = img.decodePng(
          File('assets/characters/masks/${scene}_$piece.png').readAsBytesSync(),
        )!;
        return m.getPixel((m.width * fx).round(), (m.height * fy).round()).a.toInt();
      }

      // Wooden chair & desks must stay untouched (alpha == 0).
      expect(maskAlpha('girl_studying_normal', 'girl_top', 0.28, 0.48), 0);
      expect(maskAlpha('girl_studying_normal', 'girl_top', 0.50, 0.64), 0);
      expect(maskAlpha('girl_homework_normal', 'girl_top', 0.50, 0.86), 0);
      expect(maskAlpha('girl_coding_normal', 'girl_top', 0.80, 0.83), 0);

      // Calm-teal cushion, hands, & thought cloud must stay untouched.
      expect(maskAlpha('girl_relaxing_happy', 'girl_hijab', 0.10, 0.65), 0);
      expect(maskAlpha('girl_relaxing_happy', 'girl_top', 0.10, 0.65), 0);
      expect(maskAlpha('girl_base', 'girl_top', 0.25, 0.45), 0); // raised waving hand
      expect(maskAlpha('girl_break_sad', 'girl_top', 0.41, 0.59), 0); // left hand on mug
      expect(maskAlpha('girl_break_sad', 'girl_hijab', 0.27, 0.24), 0);

      // Regression guard against two-tone hijab: crown (ny < 0.30) AND chest tail (ny > 0.50)
      // must both be covered in girl_relaxing_happy_girl_hijab.
      final hijab = img.decodePng(
        File('assets/characters/masks/girl_relaxing_happy_girl_hijab.png')
            .readAsBytesSync(),
      )!;
      var crownPx = 0;
      var chestTailPx = 0;
      for (var y = 0; y < hijab.height; y++) {
        for (var x = 0; x < hijab.width; x++) {
          if (hijab.getPixel(x, y).a > 128) {
            if (y < hijab.height * 0.30) crownPx++;
            if (y > hijab.height * 0.50) chestTailPx++;
          }
        }
      }
      expect(crownPx, greaterThan(1000));
      expect(chestTailPx, greaterThan(1500));
    });

    testWidgets(
      'OutfitRecolorService.loadRecolored shifts girl_relaxing_happy girl_top pixels from cream to violet without touching skin',
      (tester) async {
        await tester.runAsync(() async {
          final recolored = await OutfitRecolorService.loadRecolored(
            sceneAssetPath: 'assets/characters/rendered/girl_relaxing_happy.png',
            boyOutfit: const OutfitColorSet(),
            girlOutfit: const OutfitColorSet(secondary: Color(0xFF6B46C1)),
          );
          expect(recolored, isNotNull);
          expect(recolored!.width, 512);
          expect(recolored.height, 512);

          final outData =
              await recolored.toByteData(format: ImageByteFormat.rawRgba);
          expect(outData, isNotNull);
          final outBytes = outData!.buffer.asUint8List(
            outData.offsetInBytes,
            outData.lengthInBytes,
          );

          final srcImg = img.decodePng(
            File('assets/characters/rendered/girl_relaxing_happy.png')
                .readAsBytesSync(),
          )!;
          final maskImg = img.decodePng(
            File('assets/characters/masks/girl_relaxing_happy_girl_top.png')
                .readAsBytesSync(),
          )!;

          var shiftedVioletCount = 0;
          var checkedOutsideCount = 0;
          for (var y = 0; y < 512; y++) {
            for (var x = 0; x < 512; x++) {
              final off = (y * 512 + x) * 4;
              final mA = maskImg.getPixel(x, y).a.toInt();
              final s = srcImg.getPixel(x, y);
              final r = outBytes[off];
              final b = outBytes[off + 2];
              final a = outBytes[off + 3];
              if (mA > 200 && s.a.toInt() > 200) {
                // Cream (#F9ECD8) starts with R > B; target violet (#6B46C1) has B > R.
                if (s.r.toInt() > s.b.toInt() && b > r) {
                  shiftedVioletCount++;
                }
              } else if (mA == 0 && a == 255) {
                checkedOutsideCount++;
                expect(r, s.r.toInt());
                expect(outBytes[off + 1], s.g.toInt());
                expect(b, s.b.toInt());
              }
            }
          }
          expect(shiftedVioletCount, greaterThan(4000));
          expect(checkedOutsideCount, greaterThan(10000));
        });
      },
      timeout: const Timeout(Duration(seconds: 20)),
    );
  });
}
