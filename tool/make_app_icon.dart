import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart' as img;

/// Renders the Between Us ("بينّا") Starry Twilight brand icon across:
/// 1. Android legacy `mipmap-{mdpi..xxxhdpi}/ic_launcher{,_round}.png`
/// 2. Android pre-API-31 splash emblem `res/drawable/launch_icon.png`
/// 3. Android widget picker previews `res/drawable-nodpi/widget_preview_{medium,small}.png`
/// 4. iOS `AppIcon.appiconset/*.png` (opaque RGB, zero alpha channel; unverified without Mac)
void main() {
  const masterSize = 1024;
  final fullIcon = _renderFullIcon(masterSize);
  final emblemOnly = _renderForegroundEmblem(masterSize);

  // 1. Android legacy + round icons (5 densities x 2 variants)
  const androidDensities = <String, int>{
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
  };
  for (final entry in androidDensities.entries) {
    final dir = 'android/app/src/main/res/mipmap-${entry.key}';
    Directory(dir).createSync(recursive: true);
    final square = img.copyResize(
      fullIcon,
      width: entry.value,
      height: entry.value,
      interpolation: img.Interpolation.cubic,
    );
    File('$dir/ic_launcher.png').writeAsBytesSync(img.encodePng(square));

    final rounded = _applyCircleMask(square);
    File('$dir/ic_launcher_round.png').writeAsBytesSync(img.encodePng(rounded));
  }

  // 2. Pre-API 31 splash center emblem (transparent PNG centered over gradient)
  final launchEmblem = img.copyResize(
    emblemOnly,
    width: 360,
    height: 360,
    interpolation: img.Interpolation.cubic,
  );
  File('android/app/src/main/res/drawable/launch_icon.png')
      .writeAsBytesSync(img.encodePng(launchEmblem));

  // 3. iOS AppIcon set (must be opaque 3-channel RGB for App Store Connect)
  const iosSpecs = <String, int>{
    'Icon-App-20x20@1x.png': 20,
    'Icon-App-20x20@2x.png': 40,
    'Icon-App-20x20@3x.png': 60,
    'Icon-App-29x29@1x.png': 29,
    'Icon-App-29x29@2x.png': 58,
    'Icon-App-29x29@3x.png': 87,
    'Icon-App-40x40@1x.png': 40,
    'Icon-App-40x40@2x.png': 80,
    'Icon-App-40x40@3x.png': 120,
    'Icon-App-60x60@2x.png': 120,
    'Icon-App-60x60@3x.png': 180,
    'Icon-App-76x76@1x.png': 76,
    'Icon-App-76x76@2x.png': 152,
    'Icon-App-83.5x83.5@2x.png': 167,
    'Icon-App-1024x1024@1x.png': 1024,
  };
  const iosDir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
  for (final entry in iosSpecs.entries) {
    final resized = img.copyResize(
      fullIcon,
      width: entry.value,
      height: entry.value,
      interpolation: img.Interpolation.cubic,
    );
    final opaque = img.Image(width: entry.value, height: entry.value, numChannels: 3);
    for (var y = 0; y < entry.value; y++) {
      for (var x = 0; x < entry.value; x++) {
        final p = resized.getPixel(x, y);
        opaque.setPixelRgb(x, y, p.r.toInt(), p.g.toInt(), p.b.toInt());
      }
    }
    File('$iosDir/${entry.key}').writeAsBytesSync(img.encodePng(opaque));
  }

  // 4. Widget picker previews (medium 500x250, small 260x260)
  _writeWidgetPreviews();

  stdout.writeln(
    'Generated Android icons (5x2), launch_icon.png, 15 iOS AppIcon files, and 2 widget previews.',
  );
}

img.Image _renderFullIcon(int size) {
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  // Diagonal twilight gradient #082674 -> #0F4456 + subtle radial glow behind center
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final t = ((x + y) / (2.0 * (size - 1))).clamp(0.0, 1.0);
      final dx = (x - size * 0.5) / (size * 0.5);
      final dy = (y - size * 0.5) / (size * 0.5);
      final dist = math.sqrt(dx * dx + dy * dy);
      final glow = (1.0 - (dist / 0.85)).clamp(0.0, 1.0);
      final glowPow = glow * glow * 0.22;

      var r = _lerp(8, 15, t) + glowPow * 135;
      var g = _lerp(38, 68, t) + glowPow * 115;
      var b = _lerp(116, 86, t) + glowPow * 195;
      canvas.setPixelRgba(
        x,
        y,
        r.round().clamp(0, 255),
        g.round().clamp(0, 255),
        b.round().clamp(0, 255),
        255,
      );
    }
  }
  final fg = _renderForegroundEmblem(size);
  img.compositeImage(canvas, fg);
  return canvas;
}

img.Image _renderForegroundEmblem(int size) {
  final canvas = img.Image(width: size, height: size, numChannels: 4);
  final s = size / 108.0;

  // Crescent moon: outer circle (52, 51, r=23.5) minus inner cutout (60.6, 45.8, r=21.2)
  _drawCrescent(
    canvas,
    cx1: 52.0 * s,
    cy1: 51.5 * s,
    r1: 23.0 * s,
    cx2: 61.0 * s,
    cy2: 46.2 * s,
    r2: 20.6 * s,
    color: img.ColorRgba8(245, 243, 255, 255),
  );

  // Primary lavender heart (#9681D9)
  _drawHeart(
    canvas,
    cx: 53.0 * s,
    cy: 57.5 * s,
    scale: 12.5 * s,
    color: img.ColorRgba8(150, 129, 217, 255),
  );

  // Companion blush-rose heart (#F4A5C4)
  _drawHeart(
    canvas,
    cx: 65.2 * s,
    cy: 50.0 * s,
    scale: 9.6 * s,
    color: img.ColorRgba8(244, 165, 196, 255),
  );

  // 4-point sparkle stars strictly inside safe zone
  _drawStar(canvas, cx: 34.0 * s, cy: 38.2 * s, r: 4.2 * s, color: img.ColorRgba8(245, 243, 255, 235));
  _drawStar(canvas, cx: 73.0 * s, cy: 34.2 * s, r: 3.3 * s, color: img.ColorRgba8(233, 221, 251, 215));
  img.fillCircle(canvas, x: (74.0 * s).round(), y: (69.0 * s).round(), radius: (1.5 * s).round(), color: img.ColorRgba8(255, 255, 255, 205));
  img.fillCircle(canvas, x: (33.0 * s).round(), y: (67.0 * s).round(), radius: (1.3 * s).round(), color: img.ColorRgba8(255, 255, 255, 185));

  return canvas;
}

void _drawCrescent(
  img.Image imgOut, {
  required double cx1,
  required double cy1,
  required double r1,
  required double cx2,
  required double cy2,
  required double r2,
  required img.ColorRgba8 color,
}) {
  final minX = (cx1 - r1 - 2).floor().clamp(0, imgOut.width - 1);
  final maxX = (cx1 + r1 + 2).ceil().clamp(0, imgOut.width - 1);
  final minY = (cy1 - r1 - 2).floor().clamp(0, imgOut.height - 1);
  final maxY = (cy1 + r1 + 2).ceil().clamp(0, imgOut.height - 1);

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final d1 = math.sqrt((x - cx1) * (x - cx1) + (y - cy1) * (y - cy1));
      final d2 = math.sqrt((x - cx2) * (x - cx2) + (y - cy2) * (y - cy2));
      final aOuter = (r1 + 0.7 - d1).clamp(0.0, 1.0);
      final aCut = (d2 - (r2 - 0.7)).clamp(0.0, 1.0);
      final a = math.min(aOuter, aCut);
      if (a > 0) {
        _blendPixel(imgOut, x, y, color, a);
      }
    }
  }
}

void _drawHeart(
  img.Image imgOut, {
  required double cx,
  required double cy,
  required double scale,
  required img.ColorRgba8 color,
}) {
  final pad = (scale * 1.6).ceil();
  final minX = (cx - pad).floor().clamp(0, imgOut.width - 1);
  final maxX = (cx + pad).ceil().clamp(0, imgOut.width - 1);
  final minY = (cy - pad).floor().clamp(0, imgOut.height - 1);
  final maxY = (cy + pad).ceil().clamp(0, imgOut.height - 1);

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      // Exact gradient-normalized SDF for (x^2 + y^2 - 1)^3 - x^2 * y^3 <= 0
      final nx = (x - cx) / scale;
      final ny = -(y - cy) / scale + 0.12;
      final a = nx * nx + ny * ny - 1.0;
      final val = a * a * a - nx * nx * ny * ny * ny;
      final dfdx = 6.0 * nx * a * a - 2.0 * nx * ny * ny * ny;
      final dfdy = 6.0 * ny * a * a - 3.0 * nx * nx * ny * ny;
      final grad = math.sqrt(dfdx * dfdx + dfdy * dfdy);
      final signedPx = grad > 1e-4 ? (val / grad) * scale : (val <= 0 ? -2.0 : 2.0);
      final edge = (0.7 - signedPx).clamp(0.0, 1.0);
      if (edge > 0) {
        _blendPixel(imgOut, x, y, color, edge);
      }
    }
  }
}

void _drawStar(
  img.Image imgOut, {
  required double cx,
  required double cy,
  required double r,
  required img.ColorRgba8 color,
}) {
  final pad = r.ceil() + 2;
  final minX = (cx - pad).floor().clamp(0, imgOut.width - 1);
  final maxX = (cx + pad).ceil().clamp(0, imgOut.width - 1);
  final minY = (cy - pad).floor().clamp(0, imgOut.height - 1);
  final maxY = (cy + pad).ceil().clamp(0, imgOut.height - 1);

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final dx = (x - cx).abs();
      final dy = (y - cy).abs();
      final norm = (math.pow(dx / r, 0.55) + math.pow(dy / r, 0.55)).toDouble();
      final alpha = ((1.0 - norm) * r * 0.65 + 0.5).clamp(0.0, 1.0);
      if (alpha > 0) {
        _blendPixel(imgOut, x, y, color, alpha);
      }
    }
  }
}

void _blendPixel(img.Image imgOut, int x, int y, img.ColorRgba8 fg, double coverage) {
  final srcA = (fg.a / 255.0) * coverage;
  if (srcA <= 0) return;
  final dst = imgOut.getPixel(x, y);
  final dstA = dst.a / 255.0;
  final outA = srcA + dstA * (1.0 - srcA);
  if (outA <= 0) return;
  final outR = (fg.r * srcA + dst.r * dstA * (1.0 - srcA)) / outA;
  final outG = (fg.g * srcA + dst.g * dstA * (1.0 - srcA)) / outA;
  final outB = (fg.b * srcA + dst.b * dstA * (1.0 - srcA)) / outA;
  imgOut.setPixelRgba(
    x,
    y,
    outR.round().clamp(0, 255),
    outG.round().clamp(0, 255),
    outB.round().clamp(0, 255),
    (outA * 255).round().clamp(0, 255),
  );
}

img.Image _applyCircleMask(img.Image src) {
  final out = img.Image(width: src.width, height: src.height, numChannels: 4);
  final r = src.width / 2.0 - 0.5;
  final c = (src.width - 1) / 2.0;
  for (var y = 0; y < src.height; y++) {
    for (var x = 0; x < src.width; x++) {
      final d = math.sqrt((x - c) * (x - c) + (y - c) * (y - c));
      final a = (r + 0.7 - d).clamp(0.0, 1.0);
      if (a <= 0) continue;
      final p = src.getPixel(x, y);
      out.setPixelRgba(
        x,
        y,
        p.r.toInt(),
        p.g.toInt(),
        p.b.toInt(),
        (p.a * a).round().clamp(0, 255),
      );
    }
  }
  return out;
}

void _writeWidgetPreviews() {
  final boyFile = File('assets/characters/rendered/boy_studying_normal.png');
  final girlFile = File('assets/characters/rendered/girl_studying_normal.png');
  final boy = boyFile.existsSync() ? img.decodePng(boyFile.readAsBytesSync()) : null;
  final girl = girlFile.existsSync() ? img.decodePng(girlFile.readAsBytesSync()) : null;

  // Medium 4x2 preview: soft radial halos + avatars + availability dots + frosted text pills
  final med = _roundedTwilightCard(500, 250, 28);
  _drawSoftHalo(med, cx: 136, cy: 96, r: 78, color: img.ColorRgba8(150, 129, 217, 52));
  _drawSoftHalo(med, cx: 364, cy: 96, r: 78, color: img.ColorRgba8(244, 165, 196, 48));
  if (boy != null && girl != null) {
    final bResized = img.copyResize(boy, width: 126, height: 126, interpolation: img.Interpolation.cubic);
    final gResized = img.copyResize(girl, width: 126, height: 126, interpolation: img.Interpolation.cubic);
    img.compositeImage(med, bResized, dstX: 73, dstY: 26);
    img.compositeImage(med, gResized, dstX: 301, dstY: 26);
  }
  // Availability dots + name & status indicator pills (matches live widget proportions)
  img.fillCircle(med, x: 96, y: 169, radius: 5, color: img.ColorRgba8(52, 211, 153, 255));
  _fillPill(med, x: 109, y: 164, w: 68, h: 10, color: img.ColorRgba8(245, 243, 255, 225));
  _fillPill(med, x: 98, y: 182, w: 78, h: 7, color: img.ColorRgba8(213, 209, 236, 155));

  img.fillCircle(med, x: 324, y: 169, radius: 5, color: img.ColorRgba8(251, 191, 36, 255));
  _fillPill(med, x: 337, y: 164, w: 68, h: 10, color: img.ColorRgba8(245, 243, 255, 225));
  _fillPill(med, x: 326, y: 182, w: 78, h: 7, color: img.ColorRgba8(213, 209, 236, 155));

  // Bottom sync timestamp indicator pill
  _fillPill(med, x: 215, y: 214, w: 70, h: 7, color: img.ColorRgba8(213, 209, 236, 120));
  File('android/app/src/main/res/drawable-nodpi/widget_preview_medium.png')
      .writeAsBytesSync(img.encodePng(med));

  // Small 2x2 preview: compact avatars + dots + name pills
  final small = _roundedTwilightCard(260, 260, 28);
  _drawSoftHalo(small, cx: 74, cy: 108, r: 58, color: img.ColorRgba8(150, 129, 217, 52));
  _drawSoftHalo(small, cx: 186, cy: 108, r: 58, color: img.ColorRgba8(244, 165, 196, 48));
  if (boy != null && girl != null) {
    final bSmall = img.copyResize(boy, width: 100, height: 100, interpolation: img.Interpolation.cubic);
    final gSmall = img.copyResize(girl, width: 100, height: 100, interpolation: img.Interpolation.cubic);
    img.compositeImage(small, bSmall, dstX: 24, dstY: 52);
    img.compositeImage(small, gSmall, dstX: 136, dstY: 52);
  }
  img.fillCircle(small, x: 46, y: 174, radius: 4, color: img.ColorRgba8(52, 211, 153, 255));
  _fillPill(small, x: 56, y: 170, w: 44, h: 8, color: img.ColorRgba8(245, 243, 255, 225));
  img.fillCircle(small, x: 158, y: 174, radius: 4, color: img.ColorRgba8(251, 191, 36, 255));
  _fillPill(small, x: 168, y: 170, w: 44, h: 8, color: img.ColorRgba8(245, 243, 255, 225));
  File('android/app/src/main/res/drawable-nodpi/widget_preview_small.png')
      .writeAsBytesSync(img.encodePng(small));
}

void _drawSoftHalo(
  img.Image target, {
  required int cx,
  required int cy,
  required int r,
  required img.ColorRgba8 color,
}) {
  final minX = (cx - r).clamp(0, target.width - 1);
  final maxX = (cx + r).clamp(0, target.width - 1);
  final minY = (cy - r).clamp(0, target.height - 1);
  final maxY = (cy + r).clamp(0, target.height - 1);
  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final d = math.sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy)) / r;
      if (d >= 1.0) continue;
      final fade = (1.0 - d) * (1.0 - d);
      _blendPixel(target, x, y, color, fade);
    }
  }
}

void _fillPill(
  img.Image target, {
  required int x,
  required int y,
  required int w,
  required int h,
  required img.ColorRgba8 color,
}) {
  final rad = h / 2.0;
  for (var py = y; py < y + h && py < target.height; py++) {
    for (var px = x; px < x + w && px < target.width; px++) {
      final dx = math.max(0.0, math.max(rad - (px - x), (px - x) - (w - 1 - rad)));
      final dy = (py - y) - (h - 1) / 2.0;
      if (dx * dx + dy * dy <= rad * rad) {
        _blendPixel(target, px, py, color, 1.0);
      }
    }
  }
}

img.Image _roundedTwilightCard(int w, int h, int radius) {
  final card = img.Image(width: w, height: h, numChannels: 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final dx = math.max(0, math.max(radius - x, x - (w - 1 - radius)));
      final dy = math.max(0, math.max(radius - y, y - (h - 1 - radius)));
      final cornerDist = math.sqrt(dx * dx + dy * dy);
      if (dx > 0 && dy > 0 && cornerDist > radius) continue;
      final t = (y / (h - 1)).clamp(0.0, 1.0);
      final r = _lerp(14, 16, t).round();
      final g = _lerp(27, 58, t).round();
      final b = _lerp(62, 74, t).round();
      card.setPixelRgba(x, y, r, g, b, 255);
    }
  }
  return card;
}

double _lerp(int a, int b, double t) => a + (b - a) * t;
