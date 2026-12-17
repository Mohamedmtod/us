import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Builds zero-bleed per-garment alpha masks under `assets/characters/masks/`
/// and verifies Gate 0 face/skin/hair bleed thresholds + renders a full 26-scene
/// recolored contact sheet to `build/.tmp/masks_qa/contact_sheet.png`.
void main() {
  final manifestRaw = File('assets/characters/manifest.json').readAsStringSync();
  final manifest = jsonDecode(manifestRaw) as Map<String, dynamic>;
  final scenes = (manifest['scenes'] as List<dynamic>)
      .map((e) => e as Map<String, dynamic>)
      .toList();

  final maskDir = Directory('assets/characters/masks')..createSync(recursive: true);
  final qaDir = Directory('build/.tmp/masks_qa')..createSync(recursive: true);

  // Clean stale masks first.
  for (final f in maskDir.listSync().whereType<File>()) {
    if (f.path.endsWith('.png')) f.deleteSync();
  }

  final recoloredThumbs = <_LabeledThumb>[];
  final gate0Failures = <String>[];
  var maxSkinBleedPct = 0.0;
  String worstBleedScene = '';

  for (final scene in scenes) {
    final key = scene['key'] as String;
    final assetPath = 'assets/characters/rendered/$key.png';
    final file = File(assetPath);
    if (!file.existsSync()) continue;
    final src = img.decodePng(file.readAsBytesSync());
    if (src == null) continue;

    final hasBoy = key.startsWith('boy_') || key.startsWith('together_');
    final hasGirl = key.startsWith('girl_') || key.startsWith('together_');
    final isTogether = key.startsWith('together_');
    final isSleeping = key.contains('sleeping');

    var subjectPx = 0;
    for (var y = 0; y < src.height; y++) {
      for (var x = 0; x < src.width; x++) {
        if (src.getPixel(x, y).a.toInt() >= 80) subjectPx++;
      }
    }

    final pieceMasks = <String, Uint8List>{};
    if (hasBoy) {
      pieceMasks['boy_hoodie'] = _extractPieceMask(
        src,
        piece: _Piece.boyHoodie,
        sceneKey: key,
        isTogether: isTogether,
        isSleeping: isSleeping,
      );
      pieceMasks['boy_pants'] = _extractPieceMask(
        src,
        piece: _Piece.boyPants,
        sceneKey: key,
        isTogether: isTogether,
        isSleeping: isSleeping,
      );
    }
    if (hasGirl) {
      pieceMasks['girl_hijab'] = _extractPieceMask(
        src,
        piece: _Piece.girlHijab,
        sceneKey: key,
        isTogether: isTogether,
        isSleeping: isSleeping,
      );
      pieceMasks['girl_top'] = _extractPieceMask(
        src,
        piece: _Piece.girlTop,
        sceneKey: key,
        isTogether: isTogether,
        isSleeping: isSleeping,
      );
      pieceMasks['girl_skirt'] = _extractPieceMask(
        src,
        piece: _Piece.girlSkirt,
        sceneKey: key,
        isTogether: isTogether,
        isSleeping: isSleeping,
      );
    }

    // Enforce mutual exclusivity within each character's garments before saving:
    // boy_hoodie > boy_pants, girl_hijab > girl_top > girl_skirt.
    _enforceExclusiveMasks(pieceMasks, w: src.width, h: src.height);

    // Save non-empty masks & check Gate 0 precision (bleed) + recall (coverage).
    final pieceSummary = <String>[];
    for (final entry in pieceMasks.entries) {
      final pieceKey = entry.key;
      final maskBytes = entry.value;
      final fgCount = maskBytes.where((m) => m > 128).length;
      final covPct = subjectPx == 0 ? 0.0 : (fgCount * 100.0) / subjectPx;

      final minRequiredPx = switch (pieceKey) {
        'boy_hoodie' || 'girl_hijab' => isTogether ? 500 : 1000,
        'girl_top' when !isSleeping => isTogether ? 500 : 1000,
        _ => 0,
      };
      if (minRequiredPx > 0 && fgCount < minRequiredPx) {
        gate0Failures.add(
          'LOW_RECALL ${key}_$pieceKey: ${fgCount}px (${covPct.toStringAsFixed(2)}%) < ${minRequiredPx}px',
        );
      }

      if (fgCount < 150) {
        continue;
      }
      final maskImg = _maskToGrayAlphaPng(src.width, src.height, maskBytes);
      File('assets/characters/masks/${key}_$pieceKey.png')
          .writeAsBytesSync(img.encodePng(maskImg));

      final bleedPct = pieceKey == 'girl_top'
          ? _measureGirlTopSkinBleedPct(src, maskBytes, key)
          : _measureSkinHairBleedPct(src, maskBytes);
      if (bleedPct > maxSkinBleedPct) {
        maxSkinBleedPct = bleedPct;
        worstBleedScene = '${key}_$pieceKey';
      }
      if (bleedPct > 0.5) {
        gate0Failures.add(
          'HIGH_BLEED ${key}_$pieceKey: ${bleedPct.toStringAsFixed(2)}% > 0.50%',
        );
      }
      pieceSummary.add('$pieceKey=$fgCount(${covPct.toStringAsFixed(1)}%)');
    }
    stdout.writeln('  $key -> ${pieceSummary.join(', ')}');

    // Render test recolor thumbnail for Contact Sheet visual verification.
    final recolored = _applyTestRecolor(src, pieceMasks);
    final thumb = img.copyResize(recolored, width: 160, height: 160);
    recoloredThumbs.add(_LabeledThumb(label: key, image: thumb));
  }

  // Assemble Contact Sheet (6 columns).
  const cols = 6;
  const cellW = 168;
  const cellH = 186;
  final rows = (recoloredThumbs.length / cols).ceil();
  final sheet = img.Image(
    width: cols * cellW,
    height: rows * cellH,
    numChannels: 4,
  );
  // Subtle twilight background so transparent edges & white bleed are both visible.
  img.fill(sheet, color: img.ColorRgba8(16, 48, 72, 255));

  for (var i = 0; i < recoloredThumbs.length; i++) {
    final c = i % cols;
    final r = i ~/ cols;
    final x0 = c * cellW + 4;
    final y0 = r * cellH + 4;
    img.compositeImage(sheet, recoloredThumbs[i].image, dstX: x0, dstY: y0);
    img.drawString(
      sheet,
      recoloredThumbs[i].label,
      font: img.arial14,
      x: x0,
      y: y0 + 162,
      color: img.ColorRgba8(245, 243, 255, 255),
    );
  }

  final sheetPath = '${qaDir.path}/contact_sheet.png';
  File(sheetPath).writeAsBytesSync(img.encodePng(sheet));
  stdout.writeln(
    'Generated masks for ${scenes.length} scenes. Max skin/hair overlap: '
    '${maxSkinBleedPct.toStringAsFixed(2)}% ($worstBleedScene). '
    'Contact sheet: $sheetPath',
  );
  if (gate0Failures.isNotEmpty) {
    stderr.writeln('✗ GATE 0 FAILED (${gate0Failures.length} issues):');
    for (final f in gate0Failures) {
      stderr.writeln('  - $f');
    }
    exitCode = 1;
    return;
  }

  // Mirror masks into Android assets so Flutter and Android can never drift.
  final androidMaskDir = Directory('android/app/src/main/assets/masks')
    ..createSync(recursive: true);
  for (final f in androidMaskDir.listSync().whereType<File>()) {
    if (f.path.endsWith('.png')) f.deleteSync();
  }
  var mirroredCount = 0;
  for (final f in maskDir.listSync().whereType<File>()) {
    if (!f.path.endsWith('.png')) continue;
    final name = f.uri.pathSegments.last;
    f.copySync('${androidMaskDir.path}/$name');
    mirroredCount++;
  }
  stdout.writeln('Mirrored $mirroredCount masks to ${androidMaskDir.path}');
}

enum _Piece { boyHoodie, boyPants, girlHijab, girlTop, girlSkirt }

class _LabeledThumb {
  const _LabeledThumb({required this.label, required this.image});
  final String label;
  final img.Image image;
}

Uint8List _extractPieceMask(
  img.Image src, {
  required _Piece piece,
  required String sceneKey,
  required bool isTogether,
  required bool isSleeping,
}) {
  final w = src.width;
  final h = src.height;
  final raw = Uint8List(w * h);

  for (var y = 0; y < h; y++) {
    final ny = y / h;
    for (var x = 0; x < w; x++) {
      final nx = x / w;
      final p = src.getPixel(x, y);
      if (p.a.toInt() < 210) continue;

      final r = p.r.toDouble() / 255.0;
      final g = p.g.toDouble() / 255.0;
      final b = p.b.toDouble() / 255.0;
      final hsl = _rgbToHsl(r, g, b);
      final hue = hsl.$1; // 0..360
      final sat = hsl.$2; // 0..1
      final lum = hsl.$3; // 0..1

      // Hard skin & hair exclusion across all garments.
      if (_isSkin(hue, sat, lum) || _isDarkOutlineOrHair(sat, lum)) {
        continue;
      }

      if (isTogether) {
        if (piece == _Piece.boyHoodie || piece == _Piece.boyPants) {
          if (sceneKey == 'together_sad' && nx > 0.54) continue;
          if (sceneKey != 'together_sad' && nx > 0.62) continue;
        } else {
          if (sceneKey == 'together_sad' && nx < 0.54) continue;
          if (sceneKey != 'together_sad' && nx < 0.36) continue;
        }
      }

      final isWaistUpBoy = (isTogether && !isSleeping) ||
          sceneKey == 'boy_base' ||
          sceneKey == 'boy_relaxing_happy' ||
          sceneKey == 'boy_at_work_normal' ||
          sceneKey == 'boy_coding_normal' ||
          sceneKey == 'boy_break_happy' ||
          sceneKey == 'boy_break_sad' ||
          sceneKey == 'boy_working_normal';

      final isWaistUpGirl = (isTogether && !isSleeping) ||
          sceneKey == 'girl_base' ||
          sceneKey == 'girl_relaxing_happy' ||
          sceneKey == 'girl_at_work_normal' ||
          sceneKey == 'girl_working_normal' ||
          sceneKey == 'girl_coding_normal' ||
          sceneKey == 'girl_homework_normal' ||
          sceneKey == 'girl_break_happy' ||
          sceneKey == 'girl_break_sad';

      final isBoyNoPantsVisible = sceneKey == 'boy_coding_normal' ||
          sceneKey == 'boy_at_work_normal' ||
          sceneKey == 'together_studying';

      final isGirlNoSkirtVisible = sceneKey == 'girl_coding_normal' ||
          sceneKey == 'girl_homework_normal' ||
          sceneKey == 'together_studying';

      var match = false;
      switch (piece) {
        case _Piece.boyHoodie:
          final maxY = (isSleeping || isWaistUpBoy) ? 0.94 : 0.76;
          final minY = (sceneKey == 'together_kiss_head' ||
                  sceneKey == 'together_kiss_cheek' ||
                  sceneKey == 'together_sad')
              ? 0.24
              : 0.18;
          final inBand = ny >= minY &&
              ny <= maxY &&
              !(sceneKey == 'boy_sleeping_calm' && nx < 0.36 && ny < 0.52) &&
              !(sceneKey == 'together_sleeping' &&
                  ny < 0.51 &&
                  nx >= 0.30 &&
                  nx <= 0.49);
          // Burgundy hoodie (#712C3B) lies around H 330..360 or 0..11, never warm peach skin.
          final isBurgundyHue = hue >= 325.0 || hue <= 10.5;
          match = inBand && isBurgundyHue && sat >= 0.24 && lum >= 0.12 && lum <= 0.56;
        case _Piece.boyPants:
          if (isSleeping || isBoyNoPantsVisible) break;
          final inBand = _inBoyPantsBand(
            nx: nx,
            ny: ny,
            sceneKey: sceneKey,
            isTogether: isTogether,
            isWaistUpBoy: isWaistUpBoy,
          );
          // Cool grey trousers (#A6A9B6): low sat neutral/cool, strictly below pure white.
          final isGreyBlue = (hue >= 195.0 && hue <= 275.0 && sat <= 0.24) || sat <= 0.11;
          final maxPantsLum = sceneKey == 'boy_relaxing_happy' ? 0.73 : 0.77;
          match = inBand && isGreyBlue && lum >= 0.44 && lum <= maxPantsLum;
        case _Piece.girlHijab:
          final inBand = _inGirlHijabBand(
            sceneKey: sceneKey,
            nx: nx,
            ny: ny,
            isTogether: isTogether,
            isSleeping: isSleeping,
            isWaistUpGirl: isWaistUpGirl,
          );
          // Soft lavender (#9B82DA): H 242..282, lighter than skirt & separated from dark blue pillow.
          match = inBand &&
              hue >= 242.0 &&
              hue <= 282.0 &&
              sat >= 0.24 &&
              sat <= 0.78 &&
              lum >= 0.45 &&
              lum <= 0.84;
        case _Piece.girlTop:
          final inBand = _inGirlTopBand(
            sceneKey: sceneKey,
            nx: nx,
            ny: ny,
            isTogether: isTogether,
            isSleeping: isSleeping,
            isWaistUpGirl: isWaistUpGirl,
          );
          // Strict warm cream seed strictly brighter than wooden desks/chairs (L <= 0.86),
          // plus lower-hem ribbed cuff seed for girl_relaxing_happy.
          final isMainCream = hue >= 20.0 &&
              hue <= 54.0 &&
              sat >= 0.14 &&
              sat <= 0.98 &&
              lum >= 0.87 &&
              lum <= 0.988;
          final isRelaxHemSeed = sceneKey == 'girl_relaxing_happy' &&
              nx >= 0.24 &&
              nx <= 0.44 &&
              ny >= 0.80 &&
              ny <= 0.93 &&
              hue >= 18.0 &&
              hue <= 54.0 &&
              sat >= 0.15 &&
              sat <= 0.65 &&
              lum >= 0.70 &&
              lum <= 0.96;
          match = inBand && (isMainCream || isRelaxHemSeed);
        case _Piece.girlSkirt:
          if (isSleeping || isGirlNoSkirtVisible) break;
          final inBand = _inGirlSkirtBand(
            nx: nx,
            ny: ny,
            sceneKey: sceneKey,
            isTogether: isTogether,
            isWaistUpGirl: isWaistUpGirl,
          );
          // Deep twilight indigo skirt (#3E2B68): deep dark purple below waist.
          match = inBand &&
              hue >= 242.0 &&
              hue <= 284.0 &&
              sat >= 0.24 &&
              sat <= 0.72 &&
              lum >= 0.14 &&
              lum <= 0.43;
      }

      if (match) {
        raw[y * w + x] = 255;
      }
    }
  }

  // Keep only significant connected components so isolated props/eyes never slip in.
  final maxHijabStartY = sceneKey == 'together_im_here'
      ? 0.78
      : sceneKey == 'together_hug'
          ? 0.76
          : (isTogether ||
                  sceneKey == 'girl_break_happy' ||
                  sceneKey == 'girl_break_sad')
              ? 0.74
              : 0.62;
  var filtered = _filterComponents(
    raw,
    w,
    h,
    minArea: piece == _Piece.girlHijab
        ? (sceneKey == 'together_im_here' ? 60 : 110)
        : (piece == _Piece.girlTop ? (isTogether ? 65 : 140) : 280),
    maxStartY: (piece == _Piece.girlHijab && !isSleeping)
        ? (h * maxHijabStartY).round()
        : null,
  );
  if (piece == _Piece.girlHijab) {
    filtered = _dropFloatingHijabProps(filtered, w, h);
  }

  // Ink-bounded region growing + enclosed cavity closing for smooth, solid garment
  // masks without desk/chair bleed or speckled fold pinholes.
  final refined = switch (piece) {
    _Piece.boyHoodie => _growAndFillBoyHoodie(
        src,
        filtered,
        w,
        h,
        sceneKey: sceneKey,
        isTogether: isTogether,
        isSleeping: isSleeping,
      ),
    _Piece.boyPants => _growAndFillBoyPants(
        src,
        filtered,
        w,
        h,
        sceneKey: sceneKey,
        isTogether: isTogether,
        isSleeping: isSleeping,
      ),
    _Piece.girlTop => _growAndFillGirlTop(
        src,
        filtered,
        w,
        h,
        sceneKey: sceneKey,
        isTogether: isTogether,
        isSleeping: isSleeping,
      ),
    _Piece.girlHijab => _growAndFillGirlHijab(
        src,
        filtered,
        w,
        h,
        sceneKey: sceneKey,
        isTogether: isTogether,
        isSleeping: isSleeping,
      ),
    _Piece.girlSkirt => _growAndFillGirlSkirt(
        src,
        filtered,
        w,
        h,
        sceneKey: sceneKey,
        isTogether: isTogether,
        isSleeping: isSleeping,
      ),
  };

  // 1px soft feathering only into adjacent garment pixels so outlines stay sharp.
  return _featherEdges(refined, w, h);
}

bool _inGirlHijabBand({
  required String sceneKey,
  required double nx,
  required double ny,
  required bool isTogether,
  required bool isSleeping,
  required bool isWaistUpGirl,
}) {
  if (isSleeping) {
    if (sceneKey == 'together_sleeping') {
      return ny >= 0.18 &&
          ny <= 0.695 &&
          nx >= 0.50 &&
          nx <= 0.815 &&
          !(nx < 0.535 && ny > 0.48) &&
          !(nx > 0.775 && ny > 0.32 && ny < 0.63) &&
          !(nx > 0.755 && ny < 0.42);
    }
    if (sceneKey == 'girl_sleeping_calm') {
      return nx >= 0.195 &&
          nx <= 0.54 &&
          ny >= 0.22 &&
          ny <= 0.56 &&
          !(nx >= 0.385 && ny <= 0.305) &&
          !(nx < 0.30 && ny > 0.45);
    }
    if (sceneKey == 'girl_sleeping_missing_you') {
      return nx >= 0.305 &&
          nx <= 0.66 &&
          ny >= 0.15 &&
          ny <= 0.57 &&
          !(nx < 0.415 && ny > 0.44);
    }
    return ny >= 0.10 && ny <= 0.60;
  }
  if (isTogether) {
    if (sceneKey == 'together_hug') {
      return ny >= 0.10 && ny <= 0.78 && nx >= 0.44;
    }
    if (sceneKey == 'together_im_here') {
      return ny >= 0.10 && ny <= 0.79 && nx >= 0.50;
    }
    return ny >= 0.10 && ny <= 0.72;
  }
  if (sceneKey == 'girl_working_normal') {
    return ny >= 0.04 &&
        ((ny <= 0.44 && nx >= 0.30 && nx <= 0.64) ||
            (ny <= 0.66 && nx >= 0.455 && nx <= 0.615));
  }
  if (sceneKey == 'girl_at_work_normal') {
    return ny >= 0.04 && ny <= 0.68 && (nx >= 0.53 || ny <= 0.495);
  }
  if (sceneKey == 'girl_studying_missing_you') {
    return ny >= 0.04 && ny <= 0.57 && !(nx >= 0.56 && ny >= 0.48);
  }
  if (sceneKey == 'girl_break_happy') {
    final inLavenderMug =
        nx >= 0.405 && nx <= 0.555 && ny >= 0.47 && ny <= 0.645;
    return ny >= 0.04 && ny <= 0.77 && !inLavenderMug;
  }
  if (sceneKey == 'girl_break_sad') {
    // Exclude floating lavender thought cloud and purple mug while including chest scarf tail.
    if (nx < 0.36 && ny < 0.36) return false;
    final inMug = nx >= 0.415 && nx <= 0.56 && ny >= 0.52 && ny <= 0.685;
    return ny >= 0.04 && ny <= 0.78 && nx >= 0.30 && nx <= 0.70 && !inMug;
  }
  return isWaistUpGirl
      ? (ny >= 0.04 && ny <= 0.75)
      : (ny >= 0.04 && ny <= 0.60);
}

bool _inGirlTopBand({
  required String sceneKey,
  required double nx,
  required double ny,
  required bool isTogether,
  required bool isSleeping,
  required bool isWaistUpGirl,
}) {
  if (isSleeping) {
    return ny >= 0.36 && ny <= 0.72;
  }
  if (isTogether) {
    if (sceneKey == 'together_studying') {
      return nx >= 0.48 && nx <= 0.915 && ny >= 0.52 && ny <= 0.77;
    }
    final maxY = isSleeping ? 0.72 : 0.84;
    return nx >= 0.36 && ny >= 0.34 && ny <= maxY;
  }
  return switch (sceneKey) {
    'girl_studying_normal' => nx >= 0.29 && nx <= 0.65 && ny >= 0.36 && ny <= 0.56,
    'girl_studying_missing_you' => nx >= 0.30 && nx <= 0.69 && ny >= 0.35 && ny <= 0.55,
    'girl_coding_normal' =>
      nx >= 0.10 && nx <= 0.64 && ny >= 0.42 && ny <= 0.775 && !(nx >= 0.61 && ny <= 0.61),
    'girl_homework_normal' => nx >= 0.20 && nx <= 0.80 && ny >= 0.39 && ny <= 0.705,
    'girl_relaxing_happy' =>
      nx >= 0.13 && nx <= 0.74 && ny >= 0.40 && ny <= 0.935 && !(nx >= 0.61 && ny <= 0.61),
    'girl_base' => nx >= 0.22 && nx <= 0.75 && ny >= 0.40 && ny <= 0.87,
    'girl_break_sad' => nx >= 0.22 && nx <= 0.78 && ny >= 0.40 && ny <= 0.83,
    'girl_break_happy' => nx >= 0.22 && nx <= 0.78 && ny >= 0.40 && ny <= 0.84,
    _ => ny >= 0.38 && ny <= (isWaistUpGirl ? 0.86 : 0.68),
  };
}

bool _inBoyPantsBand({
  required double nx,
  required double ny,
  required String sceneKey,
  required bool isTogether,
  required bool isWaistUpBoy,
}) {
  if (sceneKey == 'boy_working_normal') {
    return ny >= 0.85 && nx >= 0.18 && nx <= 0.81;
  }
  if (sceneKey == 'boy_relaxing_happy') {
    return nx <= 0.605 && ny >= 0.775 && !(nx < 0.18 && ny < 0.835);
  }
  if (isTogether) {
    if (sceneKey == 'together_sad' && nx > 0.54) return false;
    if (sceneKey != 'together_sad' && nx > 0.62) return false;
  }
  final minY = isWaistUpBoy ? 0.72 : 0.48;
  final maxY = isWaistUpBoy ? 1.0 : 0.94;
  return ny >= minY && ny <= maxY;
}

bool _inGirlSkirtBand({
  required double nx,
  required double ny,
  required String sceneKey,
  required bool isTogether,
  required bool isWaistUpGirl,
}) {
  if (isTogether) {
    if (sceneKey == 'together_sad' && nx < 0.54) return false;
    if (sceneKey != 'together_sad' && nx < 0.36) return false;
  }
  if (sceneKey == 'girl_studying_normal') {
    return ny >= 0.63 && nx >= 0.30 && nx <= 0.68;
  }
  if (sceneKey == 'girl_at_work_normal') {
    return ny >= 0.835 && nx >= 0.33 && nx <= 0.71;
  }
  final minY = (sceneKey == 'girl_break_sad')
      ? 0.72
      : (isWaistUpGirl ? 0.64 : 0.48);
  final maxY = isWaistUpGirl ? 1.0 : 0.94;
  return ny >= minY && ny <= maxY;
}

void _enforceExclusiveMasks(
  Map<String, Uint8List> pieceMasks, {
  required int w,
  required int h,
}) {
  const priority = [
    'boy_hoodie',
    'boy_pants',
    'girl_hijab',
    'girl_top',
    'girl_skirt',
  ];
  final total = w * h;
  for (var i = 0; i < total; i++) {
    var claimedBoy = false;
    var claimedGirl = false;
    for (final key in priority) {
      final mask = pieceMasks[key];
      if (mask == null || mask[i] <= 128) continue;
      if (key.startsWith('boy_')) {
        if (claimedBoy) {
          mask[i] = 0;
        } else {
          claimedBoy = true;
        }
      } else {
        if (claimedGirl) {
          mask[i] = 0;
        } else {
          claimedGirl = true;
        }
      }
    }
  }
}

Uint8List _dropFloatingHijabProps(Uint8List mask, int w, int h) {
  final visited = Uint8List(w * h);
  final queue = Queue<int>();
  final comps = <({List<int> pixels, int minX, int maxX, int minY, int maxY})>[];

  for (var i = 0; i < mask.length; i++) {
    if (mask[i] == 0 || visited[i] != 0) continue;
    final pixels = <int>[];
    var minX = w;
    var maxX = 0;
    var minY = h;
    var maxY = 0;
    visited[i] = 1;
    queue.add(i);
    while (queue.isNotEmpty) {
      final idx = queue.removeFirst();
      pixels.add(idx);
      final x = idx % w;
      final y = idx ~/ w;
      if (x < minX) minX = x;
      if (x > maxX) maxX = x;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
      if (x > 0) _tryEnqueue(idx - 1, mask, visited, queue);
      if (x + 1 < w) _tryEnqueue(idx + 1, mask, visited, queue);
      if (y > 0) _tryEnqueue(idx - w, mask, visited, queue);
      if (y + 1 < h) _tryEnqueue(idx + w, mask, visited, queue);
    }
    comps.add((pixels: pixels, minX: minX, maxX: maxX, minY: minY, maxY: maxY));
  }

  if (comps.length <= 1) return mask;
  comps.sort((a, b) => b.pixels.length.compareTo(a.pixels.length));
  final main = comps.first;
  final out = Uint8List(w * h);
  for (final idx in main.pixels) {
    out[idx] = 255;
  }
  for (final comp in comps.skip(1)) {
    final isFloatingOutsideHead = comp.pixels.length < 1200 &&
        (comp.maxX < main.minX - 4 ||
            comp.minX > main.maxX + 4 ||
            comp.maxY < main.minY + 14);
    if (!isFloatingOutsideHead) {
      for (final idx in comp.pixels) {
        out[idx] = 255;
      }
    }
  }
  return out;
}

Uint8List _growAndFillBoyHoodie(
  img.Image src,
  Uint8List seedMask,
  int w,
  int h, {
  required String sceneKey,
  required bool isTogether,
  required bool isSleeping,
}) {
  final isWaistUpBoy = (isTogether && !isSleeping) ||
      sceneKey == 'boy_base' ||
      sceneKey == 'boy_relaxing_happy' ||
      sceneKey == 'boy_at_work_normal' ||
      sceneKey == 'boy_coding_normal' ||
      sceneKey == 'boy_break_happy' ||
      sceneKey == 'boy_break_sad' ||
      sceneKey == 'boy_working_normal';
  final maxY = (isSleeping || isWaistUpBoy) ? 0.94 : 0.76;
  final minY = (sceneKey == 'together_kiss_head' ||
          sceneKey == 'together_kiss_cheek' ||
          sceneKey == 'together_sad')
      ? 0.24
      : 0.18;

  final out = Uint8List.fromList(seedMask);
  final queue = Queue<int>();
  for (var i = 0; i < out.length; i++) {
    if (out[i] != 0) queue.add(i);
  }

  while (queue.isNotEmpty) {
    final idx = queue.removeFirst();
    final x = idx % w;
    final y = idx ~/ w;

    void tryGrow(int nxPx, int nyPx) {
      if (nxPx < 0 || nyPx < 0 || nxPx >= w || nyPx >= h) return;
      final nIdx = nyPx * w + nxPx;
      if (out[nIdx] != 0) return;
      final nx = nxPx / w;
      final ny = nyPx / h;
      if (ny < minY || ny > maxY) return;
      if (sceneKey == 'boy_sleeping_calm' && nx < 0.36 && ny < 0.52) return;
      if (sceneKey == 'together_sleeping' &&
          ny < 0.51 &&
          nx >= 0.30 &&
          nx <= 0.49) {
        return;
      }
      if (isTogether) {
        if (sceneKey == 'together_sad' && nx > 0.54) return;
        if (sceneKey != 'together_sad' && nx > 0.62) return;
      }
      final p = src.getPixel(nxPx, nyPx);
      if (p.a.toInt() < 210) return;
      final hsl = _rgbToHsl(p.r / 255.0, p.g / 255.0, p.b / 255.0);
      final hue = hsl.$1;
      final sat = hsl.$2;
      final lum = hsl.$3;
      if (_isSkin(hue, sat, lum) || _isDarkOutlineOrHair(sat, lum)) return;
      final isBurgundyFold = (hue >= 318.0 || hue <= 14.0) &&
          lum <= 0.58 &&
          ((lum >= 0.15 && sat >= 0.22) || (lum >= 0.12 && sat >= 0.24));
      if (!isBurgundyFold) return;
      out[nIdx] = 255;
      queue.add(nIdx);
    }

    tryGrow(x - 1, y);
    tryGrow(x + 1, y);
    tryGrow(x, y - 1);
    tryGrow(x, y + 1);
  }

  final filled = _fillEnclosedHoles(src, out, w, h, maxHoleArea: 140, minLum: 0.12);
  return _pruneThinTendrils(filled, w, h, passes: 2);
}

Uint8List _growAndFillBoyPants(
  img.Image src,
  Uint8List seedMask,
  int w,
  int h, {
  required String sceneKey,
  required bool isTogether,
  required bool isSleeping,
}) {
  if (seedMask.every((v) => v == 0)) return seedMask;
  final isWaistUpBoy = (isTogether && !isSleeping) ||
      sceneKey == 'boy_base' ||
      sceneKey == 'boy_relaxing_happy' ||
      sceneKey == 'boy_at_work_normal' ||
      sceneKey == 'boy_coding_normal' ||
      sceneKey == 'boy_break_happy' ||
      sceneKey == 'boy_break_sad' ||
      sceneKey == 'boy_working_normal';
  final out = Uint8List.fromList(seedMask);
  final queue = Queue<int>();
  for (var i = 0; i < out.length; i++) {
    if (out[i] != 0) queue.add(i);
  }

  while (queue.isNotEmpty) {
    final idx = queue.removeFirst();
    final x = idx % w;
    final y = idx ~/ w;

    void tryGrow(int nxPx, int nyPx) {
      if (nxPx < 0 || nyPx < 0 || nxPx >= w || nyPx >= h) return;
      final nIdx = nyPx * w + nxPx;
      if (out[nIdx] != 0) return;
      if (!_inBoyPantsBand(
        nx: nxPx / w,
        ny: nyPx / h,
        sceneKey: sceneKey,
        isTogether: isTogether,
        isWaistUpBoy: isWaistUpBoy,
      )) {
        return;
      }
      final p = src.getPixel(nxPx, nyPx);
      if (p.a.toInt() < 210) return;
      final hsl = _rgbToHsl(p.r / 255.0, p.g / 255.0, p.b / 255.0);
      final hue = hsl.$1;
      final sat = hsl.$2;
      final lum = hsl.$3;
      if (_isSkin(hue, sat, lum) || _isDarkOutlineOrHair(sat, lum)) return;
      final maxPantsLum = sceneKey == 'boy_relaxing_happy' ? 0.73 : 0.80;
      final isPantsFold =
          ((hue >= 190.0 && hue <= 280.0 && sat <= 0.28) || sat <= 0.14) &&
              lum >= 0.38 &&
              lum <= maxPantsLum;
      if (!isPantsFold) return;
      out[nIdx] = 255;
      queue.add(nIdx);
    }

    tryGrow(x - 1, y);
    tryGrow(x + 1, y);
    tryGrow(x, y - 1);
    tryGrow(x, y + 1);
  }

  return _fillEnclosedHoles(src, out, w, h, maxHoleArea: 140, minLum: 0.36);
}

Uint8List _growAndFillGirlSkirt(
  img.Image src,
  Uint8List seedMask,
  int w,
  int h, {
  required String sceneKey,
  required bool isTogether,
  required bool isSleeping,
}) {
  if (seedMask.every((v) => v == 0)) return seedMask;
  final isWaistUpGirl = (isTogether && !isSleeping) ||
      sceneKey == 'girl_base' ||
      sceneKey == 'girl_relaxing_happy' ||
      sceneKey == 'girl_at_work_normal' ||
      sceneKey == 'girl_working_normal' ||
      sceneKey == 'girl_coding_normal' ||
      sceneKey == 'girl_homework_normal' ||
      sceneKey == 'girl_break_happy' ||
      sceneKey == 'girl_break_sad';
  final out = Uint8List.fromList(seedMask);
  final queue = Queue<int>();
  for (var i = 0; i < out.length; i++) {
    if (out[i] != 0) queue.add(i);
  }

  while (queue.isNotEmpty) {
    final idx = queue.removeFirst();
    final x = idx % w;
    final y = idx ~/ w;

    void tryGrow(int nxPx, int nyPx) {
      if (nxPx < 0 || nyPx < 0 || nxPx >= w || nyPx >= h) return;
      final nIdx = nyPx * w + nxPx;
      if (out[nIdx] != 0) return;
      if (!_inGirlSkirtBand(
        nx: nxPx / w,
        ny: nyPx / h,
        sceneKey: sceneKey,
        isTogether: isTogether,
        isWaistUpGirl: isWaistUpGirl,
      )) {
        return;
      }
      final p = src.getPixel(nxPx, nyPx);
      if (p.a.toInt() < 210) return;
      final hsl = _rgbToHsl(p.r / 255.0, p.g / 255.0, p.b / 255.0);
      final hue = hsl.$1;
      final sat = hsl.$2;
      final lum = hsl.$3;
      if (_isSkin(hue, sat, lum) || _isDarkOutlineOrHair(sat, lum)) return;
      final isSkirtFold = hue >= 235.0 &&
          hue <= 288.0 &&
          sat >= 0.18 &&
          sat <= 0.78 &&
          lum >= 0.12 &&
          lum <= 0.46;
      if (!isSkirtFold) return;
      out[nIdx] = 255;
      queue.add(nIdx);
    }

    tryGrow(x - 1, y);
    tryGrow(x + 1, y);
    tryGrow(x, y - 1);
    tryGrow(x, y + 1);
  }

  return _fillEnclosedHoles(src, out, w, h, maxHoleArea: 140, minLum: 0.12);
}

Uint8List _growAndFillGirlTop(
  img.Image src,
  Uint8List seedMask,
  int w,
  int h, {
  required String sceneKey,
  required bool isTogether,
  required bool isSleeping,
}) {
  final isWaistUpGirl = sceneKey == 'girl_base' ||
      sceneKey == 'girl_relaxing_happy' ||
      sceneKey == 'girl_at_work_normal' ||
      sceneKey == 'girl_working_normal' ||
      sceneKey == 'girl_coding_normal' ||
      sceneKey == 'girl_homework_normal' ||
      sceneKey == 'girl_break_happy' ||
      sceneKey == 'girl_break_sad' ||
      sceneKey.startsWith('together_');

  final out = Uint8List.fromList(seedMask);
  final queue = Queue<int>();
  for (var i = 0; i < out.length; i++) {
    if (out[i] != 0) queue.add(i);
  }

  while (queue.isNotEmpty) {
    final idx = queue.removeFirst();
    final x = idx % w;
    final y = idx ~/ w;

    void tryGrow(int nxPx, int nyPx) {
      if (nxPx < 0 || nyPx < 0 || nxPx >= w || nyPx >= h) return;
      final nIdx = nyPx * w + nxPx;
      if (out[nIdx] != 0) return;
      if (!_inGirlTopBand(
        sceneKey: sceneKey,
        nx: nxPx / w,
        ny: nyPx / h,
        isTogether: isTogether,
        isSleeping: isSleeping,
        isWaistUpGirl: isWaistUpGirl,
      )) {
        return;
      }
      final p = src.getPixel(nxPx, nyPx);
      if (p.a.toInt() < 210) return;
      final hsl = _rgbToHsl(p.r / 255.0, p.g / 255.0, p.b / 255.0);
      final hue = hsl.$1;
      final sat = hsl.$2;
      final lum = hsl.$3;

      // Dark brown ink outlines break growth before reaching wood/paper/hands.
      if (lum < 0.35) return;
      // Exclude pure-white neutral paper/steam.
      if (sat < 0.12 && lum > 0.86) return;
      // Do not invade saturated peach skin, hijab, skirt, or cool blue/teal props.
      if (sat > 0.68 && hue >= 8.0 && hue <= 32.0 && lum <= 0.80) return;
      if (hue >= 170.0 && hue <= 315.0 && sat >= 0.16) return;
      // Warm cream base & ink-bounded sweater cel-shading folds.
      final isCreamOrFold =
          ((hue >= 16.0 && hue <= 58.0 && sat <= 0.68) || sat <= 0.20 || lum >= 0.82) &&
              lum >= 0.44;
      if (!isCreamOrFold) return;

      out[nIdx] = 255;
      queue.add(nIdx);
    }

    tryGrow(x - 1, y);
    tryGrow(x + 1, y);
    tryGrow(x, y - 1);
    tryGrow(x, y + 1);
  }

  return _fillEnclosedHoles(
    src,
    out,
    w,
    h,
    maxHoleArea: 220,
    minLum: 0.36,
    allowWarmFold: true,
  );
}

Uint8List _growAndFillGirlHijab(
  img.Image src,
  Uint8List seedMask,
  int w,
  int h, {
  required String sceneKey,
  required bool isTogether,
  required bool isSleeping,
}) {
  final isWaistUpGirl = sceneKey == 'girl_base' ||
      sceneKey == 'girl_relaxing_happy' ||
      sceneKey == 'girl_at_work_normal' ||
      sceneKey == 'girl_working_normal' ||
      sceneKey == 'girl_coding_normal' ||
      sceneKey == 'girl_homework_normal' ||
      sceneKey == 'girl_break_happy' ||
      sceneKey == 'girl_break_sad' ||
      sceneKey.startsWith('together_');

  final out = Uint8List.fromList(seedMask);
  final queue = Queue<int>();
  for (var i = 0; i < out.length; i++) {
    if (out[i] != 0) queue.add(i);
  }

  while (queue.isNotEmpty) {
    final idx = queue.removeFirst();
    final x = idx % w;
    final y = idx ~/ w;

    void tryGrow(int nxPx, int nyPx) {
      if (nxPx < 0 || nyPx < 0 || nxPx >= w || nyPx >= h) return;
      final nIdx = nyPx * w + nxPx;
      if (out[nIdx] != 0) return;
      if (!_inGirlHijabBand(
        sceneKey: sceneKey,
        nx: nxPx / w,
        ny: nyPx / h,
        isTogether: isTogether,
        isSleeping: isSleeping,
        isWaistUpGirl: isWaistUpGirl,
      )) {
        return;
      }
      final p = src.getPixel(nxPx, nyPx);
      if (p.a.toInt() < 210) return;
      final hsl = _rgbToHsl(p.r / 255.0, p.g / 255.0, p.b / 255.0);
      final hue = hsl.$1;
      final sat = hsl.$2;
      final lum = hsl.$3;

      if (lum < 0.36) return;
      if (_isSkin(hue, sat, lum)) return;
      final isLavender = hue >= 235.0 &&
          hue <= 288.0 &&
          sat >= 0.16 &&
          sat <= 0.84 &&
          lum >= 0.38 &&
          lum <= 0.88;
      if (!isLavender) return;

      out[nIdx] = 255;
      queue.add(nIdx);
    }

    tryGrow(x - 1, y);
    tryGrow(x + 1, y);
    tryGrow(x, y - 1);
    tryGrow(x, y + 1);
  }

  return _fillEnclosedHoles(src, out, w, h, maxHoleArea: 140, minLum: 0.36);
}

Uint8List _fillEnclosedHoles(
  img.Image src,
  Uint8List mask,
  int w,
  int h, {
  required int maxHoleArea,
  required double minLum,
  bool allowWarmFold = false,
}) {
  final out = Uint8List.fromList(mask);
  final visited = Uint8List(w * h);
  final queue = Queue<int>();

  for (var i = 0; i < out.length; i++) {
    if (out[i] != 0 || visited[i] != 0) continue;
    final comp = <int>[];
    var touchesBorder = false;
    visited[i] = 1;
    queue.add(i);

    while (queue.isNotEmpty) {
      final idx = queue.removeFirst();
      final x = idx % w;
      final y = idx ~/ w;
      if (x == 0 || x == w - 1 || y == 0 || y == h - 1) {
        touchesBorder = true;
      }
      comp.add(idx);

      void checkNeighbor(int nx, int ny) {
        if (nx < 0 || ny < 0 || nx >= w || ny >= h) return;
        final nIdx = ny * w + nx;
        if (out[nIdx] == 0 && visited[nIdx] == 0) {
          visited[nIdx] = 1;
          queue.add(nIdx);
        }
      }

      checkNeighbor(x - 1, y);
      checkNeighbor(x + 1, y);
      checkNeighbor(x, y - 1);
      checkNeighbor(x, y + 1);
    }

    if (!touchesBorder && comp.length <= maxHoleArea) {
      for (final idx in comp) {
        final p = src.getPixel(idx % w, idx ~/ w);
        if (p.a.toInt() < 210) continue;
        final hsl = _rgbToHsl(p.r / 255.0, p.g / 255.0, p.b / 255.0);
        final skinOk = allowWarmFold
            ? !(hsl.$2 > 0.68 && hsl.$1 >= 8.0 && hsl.$1 <= 32.0 && hsl.$3 <= 0.80)
            : !_isSkin(hsl.$1, hsl.$2, hsl.$3);
        if (hsl.$3 >= minLum && skinOk) {
          out[idx] = 255;
        }
      }
    }
  }
  return out;
}

bool _isSkin(double hue, double sat, double lum) {
  return hue >= 11.0 && hue <= 45.0 && sat >= 0.18 && sat <= 0.66 && lum >= 0.42 && lum <= 0.79;
}

bool _isDarkOutlineOrHair(double sat, double lum) {
  if (lum < 0.115) return true;
  if (lum < 0.145 && sat < 0.24) return true;
  return lum < 0.20 && sat < 0.22;
}

Uint8List _pruneThinTendrils(Uint8List mask, int w, int h, {int passes = 2}) {
  var current = Uint8List.fromList(mask);
  for (var pass = 0; pass < passes; pass++) {
    final next = Uint8List.fromList(current);
    for (var y = 1; y < h - 1; y++) {
      for (var x = 1; x < w - 1; x++) {
        final idx = y * w + x;
        if (current[idx] == 0) continue;
        var neighbors = 0;
        if (current[idx - 1] != 0) neighbors++;
        if (current[idx + 1] != 0) neighbors++;
        if (current[idx - w] != 0) neighbors++;
        if (current[idx + w] != 0) neighbors++;
        if (neighbors <= 1) {
          next[idx] = 0;
        }
      }
    }
    current = next;
  }
  return current;
}

Uint8List _filterComponents(
  Uint8List raw,
  int w,
  int h, {
  required int minArea,
  int? maxStartY,
}) {
  final visited = Uint8List(w * h);
  final out = Uint8List(w * h);
  final queue = Queue<int>();

  for (var i = 0; i < raw.length; i++) {
    if (raw[i] == 0 || visited[i] != 0) continue;
    final comp = <int>[];
    var minY = h;
    visited[i] = 1;
    queue.add(i);
    while (queue.isNotEmpty) {
      final idx = queue.removeFirst();
      comp.add(idx);
      final x = idx % w;
      final y = idx ~/ w;
      if (y < minY) minY = y;
      if (x > 0) _tryEnqueue(idx - 1, raw, visited, queue);
      if (x + 1 < w) _tryEnqueue(idx + 1, raw, visited, queue);
      if (y > 0) _tryEnqueue(idx - w, raw, visited, queue);
      if (y + 1 < h) _tryEnqueue(idx + w, raw, visited, queue);
    }
    if (comp.length >= minArea && (maxStartY == null || minY <= maxStartY)) {
      for (final idx in comp) {
        out[idx] = 255;
      }
    }
  }
  return out;
}

void _tryEnqueue(int nIdx, Uint8List raw, Uint8List visited, Queue<int> queue) {
  if (raw[nIdx] != 0 && visited[nIdx] == 0) {
    visited[nIdx] = 1;
    queue.add(nIdx);
  }
}

Uint8List _featherEdges(Uint8List mask, int w, int h) {
  final out = Uint8List.fromList(mask);
  for (var y = 1; y < h - 1; y++) {
    for (var x = 1; x < w - 1; x++) {
      final idx = y * w + x;
      if (mask[idx] != 255) continue;
      var emptyNeighbors = 0;
      if (mask[idx - 1] == 0) emptyNeighbors++;
      if (mask[idx + 1] == 0) emptyNeighbors++;
      if (mask[idx - w] == 0) emptyNeighbors++;
      if (mask[idx + w] == 0) emptyNeighbors++;
      if (emptyNeighbors > 0) {
        out[idx] = 200;
      }
    }
  }
  return out;
}

img.Image _maskToGrayAlphaPng(int w, int h, Uint8List mask) {
  final out = img.Image(width: w, height: h, numChannels: 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final v = mask[y * w + x];
      out.setPixelRgba(x, y, 255, 255, 255, v);
    }
  }
  return out;
}

double _measureGirlTopSkinBleedPct(
  img.Image src,
  Uint8List mask,
  String sceneKey,
) {
  var fg = 0;
  var bleed = 0;
  final w = src.width;
  final h = src.height;
  final headCutY = switch (sceneKey) {
    'together_studying' => h * 0.54,
    'girl_studying_normal' => h * 0.35,
    'girl_studying_missing_you' => h * 0.34,
    _ when sceneKey.contains('sleeping') => 0.0,
    _ => h * 0.40,
  };
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (mask[y * w + x] < 128) continue;
      fg++;
      if (y < headCutY) {
        bleed++;
        continue;
      }
      final p = src.getPixel(x, y);
      final hsl = _rgbToHsl(p.r / 255.0, p.g / 255.0, p.b / 255.0);
      final isPeachSkin = hsl.$1 >= 8.0 &&
          hsl.$1 <= 32.0 &&
          hsl.$2 >= 0.68 &&
          hsl.$3 >= 0.42 &&
          hsl.$3 <= 0.80;
      if (isPeachSkin || _isDarkOutlineOrHair(hsl.$2, hsl.$3)) {
        bleed++;
      }
    }
  }
  return fg == 0 ? 0.0 : (bleed / fg) * 100.0;
}

double _measureSkinHairBleedPct(img.Image src, Uint8List mask) {
  var fg = 0;
  var bleed = 0;
  final w = src.width;
  final h = src.height;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      if (mask[y * w + x] < 128) continue;
      fg++;
      final p = src.getPixel(x, y);
      final hsl = _rgbToHsl(p.r / 255.0, p.g / 255.0, p.b / 255.0);
      if (_isSkin(hsl.$1, hsl.$2, hsl.$3) || _isDarkOutlineOrHair(hsl.$2, hsl.$3)) {
        bleed++;
      }
    }
  }
  return fg == 0 ? 0.0 : (bleed / fg) * 100.0;
}

img.Image _applyTestRecolor(img.Image src, Map<String, Uint8List> masks) {
  final targets = <String, List<int>>{
    'boy_hoodie': [0x1F, 0x6F, 0x5B], // Emerald
    'boy_pants': [0x2D, 0x3A, 0x4F], // Slate Navy
    'girl_hijab': [0xD9, 0x6B, 0x98], // Soft Rose
    'girl_top': [0x2C, 0x7B, 0x91], // Calm Teal (verifies zero beige fold halo)
    'girl_skirt': [0x1F, 0x5E, 0x5B], // Deep Teal
  };
  final out = img.Image.from(src);
  final w = src.width;
  final h = src.height;

  for (final entry in masks.entries) {
    final targetRgb = targets[entry.key]!;
    final targetHsl = _rgbToHsl(
      targetRgb[0] / 255.0,
      targetRgb[1] / 255.0,
      targetRgb[2] / 255.0,
    );
    final mask = entry.value;
    if (mask.where((m) => m > 128).length < 150) continue;

    // Compute median source lightness so shadow/highlight folds stay natural.
    final lums = <double>[];
    for (var i = 0; i < mask.length; i++) {
      if (mask[i] < 180) continue;
      final p = src.getPixel(i % w, i ~/ w);
      lums.add(_rgbToHsl(p.r / 255.0, p.g / 255.0, p.b / 255.0).$3);
    }
    lums.sort();
    final srcMidLum = lums.isEmpty ? 0.5 : lums[lums.length ~/ 2];

    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final alpha = mask[y * w + x] / 255.0;
        if (alpha <= 0.01) continue;
        final p = out.getPixel(x, y);
        final srcHsl = _rgbToHsl(p.r / 255.0, p.g / 255.0, p.b / 255.0);
        final lumDelta = srcHsl.$3 - srcMidLum;
        final newLum = (targetHsl.$3 + lumDelta * 0.92).clamp(0.06, 0.96);
        final rgb = _hslToRgb(targetHsl.$1, targetHsl.$2, newLum);
        final nr = (p.r * (1 - alpha) + rgb.$1 * 255.0 * alpha).round().clamp(0, 255);
        final ng = (p.g * (1 - alpha) + rgb.$2 * 255.0 * alpha).round().clamp(0, 255);
        final nb = (p.b * (1 - alpha) + rgb.$3 * 255.0 * alpha).round().clamp(0, 255);
        out.setPixelRgba(x, y, nr, ng, nb, p.a.toInt());
      }
    }
  }
  return out;
}

(double, double, double) _rgbToHsl(double r, double g, double b) {
  final maxC = math.max(r, math.max(g, b));
  final minC = math.min(r, math.min(g, b));
  final l = (maxC + minC) / 2.0;
  if (maxC == minC) return (0.0, 0.0, l);
  final d = maxC - minC;
  final s = l > 0.5 ? d / (2.0 - maxC - minC) : d / (maxC + minC);
  double h;
  if (maxC == r) {
    h = (g - b) / d + (g < b ? 6.0 : 0.0);
  } else if (maxC == g) {
    h = (b - r) / d + 2.0;
  } else {
    h = (r - g) / d + 4.0;
  }
  return (h * 60.0, s, l);
}

(double, double, double) _hslToRgb(double h, double s, double l) {
  if (s == 0.0) return (l, l, l);
  double hue2rgb(double p, double q, double t) {
    var tt = t;
    if (tt < 0) tt += 1;
    if (tt > 1) tt -= 1;
    if (tt < 1 / 6) return p + (q - p) * 6 * tt;
    if (tt < 1 / 2) return q;
    if (tt < 2 / 3) return p + (q - p) * (2 / 3 - tt) * 6;
    return p;
  }

  final q = l < 0.5 ? l * (1 + s) : l + s - l * s;
  final p = 2 * l - q;
  final hn = h / 360.0;
  return (
    hue2rgb(p, q, hn + 1 / 3),
    hue2rgb(p, q, hn),
    hue2rgb(p, q, hn - 1 / 3),
  );
}
