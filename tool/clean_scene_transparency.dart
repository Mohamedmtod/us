import 'dart:collection';
import 'dart:io';

import 'package:image/image.dart' as img;

/// Cleans trapped interior pure-white background islands and softens hard
/// rectangular edges on character source PNGs (`assets/characters/source/`).
///
/// Always run `dart run tool/sync_character_assets.dart` immediately after
/// running this tool so Flutter 512px, Android 256px, and iOS 256px stay synced.
void main() {
  final specs = <_CleanSpec>[
    _CleanSpec(
      path: 'assets/characters/source/boy/boy_studying_normal.png',
      minArea: 50,
      inRegion: (x, y) {
        final inChairBackrest = x >= 118 && x <= 162 && y >= 220 && y <= 315;
        final inUnderDesk = x >= 120 && x <= 430 && y >= 312 && y <= 498;
        final inSneakers = x >= 265 && x <= 372 && y >= 440;
        return inChairBackrest || (inUnderDesk && !inSneakers);
      },
    ),
    _CleanSpec(
      path: 'assets/characters/source/gestures/together_kiss_head_girl.png',
      minArea: 80,
      inRegion: (x, y) => x >= 205 && x <= 338 && y >= 175 && y <= 368,
    ),
    _CleanSpec(
      path: 'assets/characters/source/gestures/together_kiss_cheek_girl.png',
      minArea: 30,
      inRegion: (x, y) => x >= 255 && x <= 338 && y >= 135 && y <= 295,
    ),
    _CleanSpec(
      path: 'assets/characters/source/boy/boy_sleeping_calm.png',
      minArea: 80,
      inRegion: (x, y) => x >= 45 && x <= 198 && y >= 340 && y <= 440,
    ),
    _CleanSpec(
      path: 'assets/characters/source/girl/girl_studying_normal.png',
      minArea: 50,
      inRegion: (x, y) {
        final inSneakers = x >= 235 && x <= 348 && y >= 432;
        return y >= 312 && !inSneakers;
      },
    ),
    _CleanSpec(
      path: 'assets/characters/source/girl/girl_studying_missing_you.png',
      minArea: 50,
      inRegion: (x, y) {
        final inSneakers = x >= 165 && x <= 268 && y >= 428;
        return y >= 312 && !inSneakers;
      },
    ),
    _CleanSpec(
      path: 'assets/characters/source/boy/boy_working_normal.png',
      minArea: 30,
      inRegion: (x, y) => y >= 300,
    ),
  ];

  for (final spec in specs) {
    final file = File(spec.path);
    if (!file.existsSync()) {
      stderr.writeln('✗ Missing ${spec.path}');
      exitCode = 1;
      continue;
    }
    final decoded = img.decodePng(file.readAsBytesSync());
    if (decoded == null) {
      stderr.writeln('✗ Failed to decode ${spec.path}');
      exitCode = 1;
      continue;
    }
    final image = decoded.numChannels == 4
        ? decoded.clone()
        : decoded.convert(numChannels: 4);
    final clearedPx = _clearInteriorWhiteIslands(
      image,
      minArea: spec.minArea,
      inRegion: spec.inRegion,
    );
    file.writeAsBytesSync(img.encodePng(image));
    stdout.writeln('✓ ${spec.path}: cleared $clearedPx interior white px');
  }

  // Soften hard rectangular edges on boy_relaxing_happy.png.
  const relaxPath = 'assets/characters/source/boy/boy_relaxing_happy.png';
  final relaxFile = File(relaxPath);
  if (!relaxFile.existsSync()) {
    stderr.writeln('✗ Missing $relaxPath');
    exitCode = 1;
    return;
  }
  final relaxDecoded = img.decodePng(relaxFile.readAsBytesSync())!;
  final relaxImg = relaxDecoded.numChannels == 4
      ? relaxDecoded.clone()
      : relaxDecoded.convert(numChannels: 4);
  final fadedPx = _softenRectangularEdges(relaxImg);
  relaxFile.writeAsBytesSync(img.encodePng(relaxImg));
  stdout.writeln('✓ $relaxPath: softened $fadedPx edge pixels');
}

class _CleanSpec {
  const _CleanSpec({
    required this.path,
    required this.minArea,
    required this.inRegion,
  });

  final String path;
  final int minArea;
  final bool Function(int x, int y) inRegion;
}

bool _isOpaqueNearWhite(img.Pixel p) =>
    p.a.toInt() >= 200 &&
    p.r.toInt() >= 240 &&
    p.g.toInt() >= 240 &&
    p.b.toInt() >= 240;

bool _isSoftEdgeWhite(img.Pixel p) =>
    p.a.toInt() > 0 &&
    p.r.toInt() >= 218 &&
    p.g.toInt() >= 218 &&
    p.b.toInt() >= 218;

int _clearInteriorWhiteIslands(
  img.Image image, {
  required int minArea,
  required bool Function(int x, int y) inRegion,
}) {
  final w = image.width;
  final h = image.height;
  final visited = List<bool>.filled(w * h, false);
  final cleared = List<bool>.filled(w * h, false);
  final queue = Queue<int>();
  var totalCleared = 0;

  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final startIdx = y * w + x;
      if (visited[startIdx] || !inRegion(x, y)) continue;
      final p = image.getPixel(x, y);
      if (!_isOpaqueNearWhite(p)) continue;

      final comp = <int>[];
      var touchesBorder = false;
      visited[startIdx] = true;
      queue.add(startIdx);

      while (queue.isNotEmpty) {
        final idx = queue.removeFirst();
        final cx = idx % w;
        final cy = idx ~/ w;
        if (cx == 0 || cx == w - 1 || cy == 0 || cy == h - 1) {
          touchesBorder = true;
        }
        comp.add(idx);

        void visit(int nx, int ny) {
          if (nx < 0 || ny < 0 || nx >= w || ny >= h) return;
          final nIdx = ny * w + nx;
          if (visited[nIdx] || !inRegion(nx, ny)) return;
          if (!_isOpaqueNearWhite(image.getPixel(nx, ny))) return;
          visited[nIdx] = true;
          queue.add(nIdx);
        }

        visit(cx - 1, cy);
        visit(cx + 1, cy);
        visit(cx, cy - 1);
        visit(cx, cy + 1);
      }

      if (!touchesBorder && comp.length >= minArea) {
        for (final idx in comp) {
          cleared[idx] = true;
          image.getPixel(idx % w, idx ~/ w).a = 0;
          totalCleared++;
        }
      }
    }
  }

  // 1px soft-edge anti-aliasing on near-white pixels touching cleared islands.
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final idx = y * w + x;
      if (cleared[idx]) continue;
      final pixel = image.getPixel(x, y);
      if (!_isSoftEdgeWhite(pixel)) continue;

      var touchesCleared = false;
      for (var dy = -1; dy <= 1 && !touchesCleared; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          final nx = x + dx;
          final ny = y + dy;
          if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
          if (cleared[ny * w + nx]) {
            touchesCleared = true;
            break;
          }
        }
      }
      if (!touchesCleared) continue;

      final intensity = (pixel.r + pixel.g + pixel.b) / 3.0;
      final factor = ((240.0 - intensity) / (240.0 - 218.0)).clamp(0.0, 1.0);
      pixel.a = (pixel.a * factor).round().clamp(0, 255);
    }
  }

  return totalCleared;
}

int _softenRectangularEdges(img.Image image) {
  final w = image.width;
  final h = image.height;
  var count = 0;

  double smoothstep(double t) {
    final c = t.clamp(0.0, 1.0);
    return c * c * (3.0 - 2.0 * c);
  }

  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final pixel = image.getPixel(x, y);
      final origA = pixel.a.toInt();
      if (origA == 0) continue;

      var factor = 1.0;
      if (x < 18 && y > 210) {
        factor *= smoothstep(x / 18.0);
      }
      if (x > 493 && y > 210) {
        factor *= smoothstep((w - 1 - x) / 18.0);
      }
      if (y > 495) {
        factor *= smoothstep((h - 1 - y) / 16.0);
      }

      if (factor < 0.999) {
        pixel.a = (origA * factor).round().clamp(0, 255);
        count++;
      }
    }
  }
  return count;
}
