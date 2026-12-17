import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/outfit_palette.dart';
import '../../../data/models/user_model.dart';

/// Immutable outfit colors for one character (`null` slot = keep default-v1).
@immutable
class OutfitColorSet {
  const OutfitColorSet({
    this.primary,
    this.secondary,
    this.tertiary,
  });

  factory OutfitColorSet.fromProfile(UserProfile? profile) {
    if (profile == null) return const OutfitColorSet();
    return OutfitColorSet(
      primary: OutfitPalette.parseColor(profile.outfitColorHex),
      secondary: OutfitPalette.parseColor(profile.outfitSecondaryHex),
      tertiary: OutfitPalette.parseColor(profile.outfitTertiaryHex),
    );
  }

  final Color? primary;
  final Color? secondary;
  final Color? tertiary;

  bool get isDefault => primary == null && secondary == null && tertiary == null;

  Color? forPiece(GarmentPiece piece) {
    switch (piece) {
      case GarmentPiece.boyHoodie:
      case GarmentPiece.girlHijab:
        return primary;
      case GarmentPiece.boyPants:
      case GarmentPiece.girlTop:
        return secondary;
      case GarmentPiece.girlSkirt:
        return tertiary;
    }
  }

  String cacheSignature() =>
      '${primary?.toARGB32() ?? 0}_${secondary?.toARGB32() ?? 0}_${tertiary?.toARGB32() ?? 0}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OutfitColorSet &&
          primary == other.primary &&
          secondary == other.secondary &&
          tertiary == other.tertiary;

  @override
  int get hashCode => Object.hash(primary, secondary, tertiary);
}

/// Pure, zero-bleed luminance-preserving HSL garment recoloring on raw RGBA8888
/// pixel buffers (`w * h * 4` bytes). Pixels outside any active mask (`alpha == 0`)
/// are copied verbatim without any modification.
Uint8List recolorRawRgbaBytes({
  required Uint8List srcRgba,
  required Map<Uint8List, Color> masksToTargets,
}) {
  final out = Uint8List.fromList(srcRgba);
  final pixelCount = srcRgba.length ~/ 4;

  for (final entry in masksToTargets.entries) {
    final maskRgba = entry.key;
    final targetColor = entry.value;
    if (maskRgba.length != srcRgba.length) continue;

    final targetHsl = _rgbToHsl(
      targetColor.r,
      targetColor.g,
      targetColor.b,
    );

    // Estimate median luminance inside solid mask pixels to preserve garment folds.
    var lumSum = 0.0;
    var lumCount = 0;
    for (var i = 0; i < pixelCount; i++) {
      final offset = i * 4;
      final maskA = maskRgba[offset + 3];
      if (maskA < 180 || out[offset + 3] < 80) continue;
      final hsl = _rgbToHsl(
        srcRgba[offset] / 255.0,
        srcRgba[offset + 1] / 255.0,
        srcRgba[offset + 2] / 255.0,
      );
      lumSum += hsl.$3;
      lumCount++;
    }
    if (lumCount == 0) continue;
    final midLum = lumSum / lumCount;

    for (var i = 0; i < pixelCount; i++) {
      final offset = i * 4;
      final maskAlphaByte = maskRgba[offset + 3];
      if (maskAlphaByte <= 2) continue;
      final alpha = maskAlphaByte / 255.0;

      final origR = out[offset] / 255.0;
      final origG = out[offset + 1] / 255.0;
      final origB = out[offset + 2] / 255.0;
      final srcHsl = _rgbToHsl(origR, origG, origB);
      final lumDelta = srcHsl.$3 - midLum;
      final newLum = (targetHsl.$3 + lumDelta * 0.90).clamp(0.06, 0.96);
      final rgb = _hslToRgb(targetHsl.$1, targetHsl.$2, newLum);

      out[offset] =
          ((out[offset] * (1.0 - alpha)) + (rgb.$1 * 255.0 * alpha))
              .round()
              .clamp(0, 255);
      out[offset + 1] =
          ((out[offset + 1] * (1.0 - alpha)) + (rgb.$2 * 255.0 * alpha))
              .round()
              .clamp(0, 255);
      out[offset + 2] =
          ((out[offset + 2] * (1.0 - alpha)) + (rgb.$3 * 255.0 * alpha))
              .round()
              .clamp(0, 255);
    }
  }
  return out;
}

/// Decodes, masks, recolors, and LRU-caches character `ui.Image`s in memory.
class OutfitRecolorService {
  OutfitRecolorService._();

  static const int _maxCacheEntries = 36;
  static final LinkedHashMap<String, ui.Image> _cache = LinkedHashMap();
  static final Map<String, Future<ui.Image?>> _inFlight = {};

  static const List<String> _gestureSceneAssets = <String>[
    'assets/characters/rendered/together_hug.png',
    'assets/characters/rendered/together_kiss_cheek.png',
    'assets/characters/rendered/together_kiss_cheek_girl.png',
    'assets/characters/rendered/together_kiss_head.png',
    'assets/characters/rendered/together_kiss_head_girl.png',
    'assets/characters/rendered/together_sad.png',
    'assets/characters/rendered/together_im_here.png',
  ];

  static Future<void> prewarmGestureScenes({
    required OutfitColorSet boyOutfit,
    required OutfitColorSet girlOutfit,
    AssetBundle? bundle,
  }) async {
    if (boyOutfit.isDefault && girlOutfit.isDefault) return;
    await Future.wait(
      _gestureSceneAssets.map(
        (asset) => loadRecolored(
          sceneAssetPath: asset,
          boyOutfit: boyOutfit,
          girlOutfit: girlOutfit,
          bundle: bundle,
        ),
      ),
    );
  }

  static String? prewarmIfCustom({
    required OutfitColorSet boyOutfit,
    required OutfitColorSet girlOutfit,
    String? lastSignature,
  }) {
    final sig = '${boyOutfit.cacheSignature()}|${girlOutfit.cacheSignature()}';
    if (sig == lastSignature) return lastSignature;
    if (!boyOutfit.isDefault || !girlOutfit.isDefault) {
      unawaited(
        prewarmGestureScenes(boyOutfit: boyOutfit, girlOutfit: girlOutfit),
      );
    }
    return sig;
  }

  static String maskAssetForPiece(String sceneKey, GarmentPiece piece) {
    final suffix = switch (piece) {
      GarmentPiece.boyHoodie => 'boy_hoodie',
      GarmentPiece.boyPants => 'boy_pants',
      GarmentPiece.girlHijab => 'girl_hijab',
      GarmentPiece.girlTop => 'girl_top',
      GarmentPiece.girlSkirt => 'girl_skirt',
    };
    return 'assets/characters/masks/${sceneKey}_$suffix.png';
  }

  static ui.Image? getCached({
    required String sceneAssetPath,
    required OutfitColorSet boyOutfit,
    required OutfitColorSet girlOutfit,
  }) {
    final key = _cacheKey(sceneAssetPath, boyOutfit, girlOutfit);
    return _cache[key];
  }

  static Future<ui.Image?> loadRecolored({
    required String sceneAssetPath,
    required OutfitColorSet boyOutfit,
    required OutfitColorSet girlOutfit,
    AssetBundle? bundle,
  }) {
    if (boyOutfit.isDefault && girlOutfit.isDefault) {
      return Future.value(null);
    }
    final key = _cacheKey(sceneAssetPath, boyOutfit, girlOutfit);
    final cached = _cache[key];
    if (cached != null) return Future.value(cached);

    return _inFlight[key] ??= _computeAndCache(
      key: key,
      sceneAssetPath: sceneAssetPath,
      boyOutfit: boyOutfit,
      girlOutfit: girlOutfit,
      bundle: bundle ?? rootBundle,
    ).whenComplete(() {
      _inFlight.remove(key);
    });
  }

  static String _cacheKey(
    String sceneAssetPath,
    OutfitColorSet boyOutfit,
    OutfitColorSet girlOutfit,
  ) =>
      '$sceneAssetPath|b:${boyOutfit.cacheSignature()}|g:${girlOutfit.cacheSignature()}';

  static Future<ui.Image?> _computeAndCache({
    required String key,
    required String sceneAssetPath,
    required OutfitColorSet boyOutfit,
    required OutfitColorSet girlOutfit,
    required AssetBundle bundle,
  }) async {
    try {
      final sceneKey = sceneAssetPath
          .split('/')
          .last
          .replaceFirst('.png', '');
      final activeTargets = <GarmentPiece, Color>{
        if (boyOutfit.primary != null) GarmentPiece.boyHoodie: boyOutfit.primary!,
        if (boyOutfit.secondary != null) GarmentPiece.boyPants: boyOutfit.secondary!,
        if (girlOutfit.primary != null) GarmentPiece.girlHijab: girlOutfit.primary!,
        if (girlOutfit.secondary != null) GarmentPiece.girlTop: girlOutfit.secondary!,
        if (girlOutfit.tertiary != null) GarmentPiece.girlSkirt: girlOutfit.tertiary!,
      };
      if (activeTargets.isEmpty) return null;

      final srcData = await bundle.load(sceneAssetPath);
      final srcBytes = srcData.buffer.asUint8List(
        srcData.offsetInBytes,
        srcData.lengthInBytes,
      );
      final srcImage = await _decodeAssetImage(srcBytes);
      final w = srcImage.width;
      final h = srcImage.height;
      final srcRgba = await _imageToRgba(srcImage);

      final masksToTargets = <Uint8List, Color>{};
      for (final entry in activeTargets.entries) {
        final maskPath = maskAssetForPiece(sceneKey, entry.key);
        try {
          final maskData = await bundle.load(maskPath);
          final maskBytes = maskData.buffer.asUint8List(
            maskData.offsetInBytes,
            maskData.lengthInBytes,
          );
          final maskImage = await _decodeAssetImage(maskBytes);
          if (maskImage.width == w && maskImage.height == h) {
            masksToTargets[await _imageToRgba(maskImage)] = entry.value;
          }
          maskImage.dispose();
        } catch (_) {
          // Scene doesn't contain this garment piece (e.g. sleeping pants).
        }
      }

      if (masksToTargets.isEmpty) {
        srcImage.dispose();
        return null;
      }

      final recoloredRgba = await compute(
        _recolorIsolateEntry,
        _RecolorPayload(
          srcRgba: srcRgba,
          masks: masksToTargets.keys.toList(growable: false),
          targetArgbs: masksToTargets.values
              .map((c) => c.toARGB32())
              .toList(growable: false),
        ),
      );
      srcImage.dispose();

      final result = await _rgbaToImage(recoloredRgba, w, h);
      if (_cache.length >= _maxCacheEntries) {
        final oldestKey = _cache.keys.first;
        _cache.remove(oldestKey)?.dispose();
      }
      _cache[key] = result;
      return result;
    } catch (e) {
      debugPrint('OutfitRecolorService failed for $sceneAssetPath: $e');
      return null;
    }
  }

  static Future<ui.Image> _decodeAssetImage(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    codec.dispose();
    return frame.image;
  }

  static Future<Uint8List> _imageToRgba(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    return data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  static Future<ui.Image> _rgbaToImage(Uint8List rgba, int width, int height) {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rgba,
      width,
      height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }
}

class _RecolorPayload {
  const _RecolorPayload({
    required this.srcRgba,
    required this.masks,
    required this.targetArgbs,
  });

  final Uint8List srcRgba;
  final List<Uint8List> masks;
  final List<int> targetArgbs;
}

Uint8List _recolorIsolateEntry(_RecolorPayload payload) {
  final masksToTargets = <Uint8List, Color>{};
  for (var i = 0; i < payload.masks.length; i++) {
    masksToTargets[payload.masks[i]] = Color(payload.targetArgbs[i]);
  }
  return recolorRawRgbaBytes(
    srcRgba: payload.srcRgba,
    masksToTargets: masksToTargets,
  );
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
