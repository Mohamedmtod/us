import 'dart:collection';
import 'dart:io';

import 'package:image/image.dart' as img;

/// Makes solid-white backgrounds transparent on character scene PNGs.
///
/// Uses a flood-fill from the image borders rather than deleting every white
/// pixel, so white details *inside* the artwork (eye whites, shoe stripes,
/// outlines) are preserved.
///
/// Usage:
///   `dart run tool/make_transparent.dart <input.png> [--out <path>] [--trim|--no-trim] [--report]`
void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/make_transparent.dart <input.png> '
        '[--out <path>] [--trim|--no-trim] [--report]');
    exitCode = 64;
    return;
  }

  final input = File(args.first);
  if (!input.existsSync()) {
    stderr.writeln('✗ Input not found: ${input.path}');
    exitCode = 1;
    return;
  }

  final outIndex = args.indexOf('--out');
  final outPath = outIndex >= 0 && outIndex + 1 < args.length
      ? args[outIndex + 1]
      : input.path.replaceFirst(RegExp(r'\.png$'), '_transparent.png');

  final report = args.contains('--report');
  final trim = args.contains('--trim') && !args.contains('--no-trim');

  final decoded = img.decodePng(input.readAsBytesSync());
  if (decoded == null) {
    stderr.writeln('✗ Failed to decode PNG: ${input.path}');
    exitCode = 1;
    return;
  }

  final result = makeTransparent(decoded, trim: trim);
  File(outPath).writeAsBytesSync(img.encodePng(result.image));

  if (report) {
    stdout.writeln('✓ ${input.path}');
    stdout.writeln('  → $outPath');
    stdout.writeln('  size: ${decoded.width}x${decoded.height} '
        '→ ${result.image.width}x${result.image.height}');
    stdout.writeln('  border pixels cleared: ${result.clearedPercent.toStringAsFixed(1)}%');
    stdout.writeln('  soft-edge pixels: ${result.softEdgeCount}');
  }
}

/// Result of a transparency pass.
class TransparentResult {
  TransparentResult(this.image, this.clearedPercent, this.softEdgeCount);

  final img.Image image;
  final double clearedPercent;
  final int softEdgeCount;
}

/// High threshold: a pixel at/above this is definitely background.
const int _solidThreshold = 242;

/// Low threshold: between [_softThreshold] and [_solidThreshold] near a
/// cleared region is a soft (anti-aliased) edge.
const int _softThreshold = 225;

bool _isSolidWhite(img.Pixel p) =>
    p.r >= _solidThreshold && p.g >= _solidThreshold && p.b >= _solidThreshold;

bool _isSoftWhite(img.Pixel p) =>
    p.r >= _softThreshold && p.g >= _softThreshold && p.b >= _softThreshold;

/// Converts [source] to RGBA, clears the border-connected white region, softens
/// the resulting edge, and optionally trims to the content bounds.
TransparentResult makeTransparent(img.Image source, {bool trim = true}) {
  final image = source.numChannels == 4
      ? source.clone()
      : source.convert(numChannels: 4);

  final width = image.width;
  final height = image.height;
  final cleared = List<bool>.filled(width * height, false);

  // BFS flood-fill from every border pixel that is solid white.
  final queue = Queue<int>();

  void seed(int x, int y) {
    final index = y * width + x;
    if (cleared[index]) return;
    if (!_isSolidWhite(image.getPixel(x, y))) return;
    cleared[index] = true;
    queue.add(index);
  }

  for (var x = 0; x < width; x++) {
    seed(x, 0);
    seed(x, height - 1);
  }
  for (var y = 0; y < height; y++) {
    seed(0, y);
    seed(width - 1, y);
  }

  while (queue.isNotEmpty) {
    final index = queue.removeFirst();
    final x = index % width;
    final y = index ~/ width;

    void visit(int nx, int ny) {
      if (nx < 0 || ny < 0 || nx >= width || ny >= height) return;
      final next = ny * width + nx;
      if (cleared[next]) return;
      if (!_isSolidWhite(image.getPixel(nx, ny))) return;
      cleared[next] = true;
      queue.add(next);
    }

    visit(x - 1, y);
    visit(x + 1, y);
    visit(x, y - 1);
    visit(x, y + 1);
  }

  // Apply alpha: fully clear the flood-filled region, and fade the soft
  // anti-aliased ring that touches it.
  var softEdges = 0;
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final pixel = image.getPixel(x, y);
      final index = y * width + x;

      if (cleared[index]) {
        pixel.a = 0;
        continue;
      }

      if (!_isSoftWhite(pixel)) continue;

      final touchesCleared = _touchesCleared(cleared, width, height, x, y);
      if (!touchesCleared) continue;

      // Map 225..242 → alpha 255..0 for a smooth edge.
      final intensity = (pixel.r + pixel.g + pixel.b) / 3.0;
      final factor =
          ((_solidThreshold - intensity) / (_solidThreshold - _softThreshold))
              .clamp(0.0, 1.0);
      pixel.a = (255 * factor).round();
      softEdges++;
    }
  }

  final output = trim ? _trim(image) : image;
  final clearedPercent = cleared.where((c) => c).length * 100 / (width * height);

  return TransparentResult(output, clearedPercent, softEdges);
}

bool _touchesCleared(
  List<bool> cleared,
  int width,
  int height,
  int x,
  int y,
) {
  for (var dy = -1; dy <= 1; dy++) {
    for (var dx = -1; dx <= 1; dx++) {
      final nx = x + dx;
      final ny = y + dy;
      if (nx < 0 || ny < 0 || nx >= width || ny >= height) continue;
      if (cleared[ny * width + nx]) return true;
    }
  }
  return false;
}

/// Trims to the opaque content bounds with a small padding, keeping a square
/// aspect so character proportions survive the resize to 512.
img.Image _trim(img.Image image) {
  var minX = image.width, minY = image.height, maxX = -1, maxY = -1;

  for (final pixel in image) {
    if (pixel.a <= 8) continue;
    if (pixel.x < minX) minX = pixel.x;
    if (pixel.x > maxX) maxX = pixel.x;
    if (pixel.y < minY) minY = pixel.y;
    if (pixel.y > maxY) maxY = pixel.y;
  }

  if (maxX < 0 || maxY < 0) return image; // fully transparent; leave as-is

  final contentW = maxX - minX + 1;
  final contentH = maxY - minY + 1;
  final pad = (contentW > contentH ? contentW : contentH) * 0.04;
  final side = (contentW > contentH ? contentW : contentH) + (pad * 2);

  // Centre the content inside a square of [side] before cropping.
  final centreX = (minX + maxX) / 2.0;
  final centreY = (minY + maxY) / 2.0;
  final left = (centreX - side / 2).round();
  final top = (centreY - side / 2).round();

  return img.copyCrop(
    image,
    x: left,
    y: top,
    width: side.round(),
    height: side.round(),
  );
}
