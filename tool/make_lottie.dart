import 'dart:convert';
import 'dart:io';

/// Generates all 7 real, multi-layer keyframed Bodymovin v5.7.4 Lottie JSON
/// files under `assets/lottie/` (replacing tiny 676-byte static circle placeholders).
void main() {
  Directory('assets/lottie').createSync(recursive: true);

  final generators = <String, Map<String, dynamic> Function()>{
    'hearts.json': _buildHearts,
    'hug_takeover.json': _buildHugTakeover,
    'kiss_takeover.json': _buildKissTakeover,
    'cheer_up_takeover.json': _buildCheerUpTakeover,
    'cloud.json': _buildCloud,
    'zzz.json': _buildZzz,
    'steam.json': _buildSteam,
    'sparkles.json': _buildSparkles,
  };

  for (final entry in generators.entries) {
    final data = entry.value();
    final jsonStr = jsonEncode(data);
    final outFile = File('assets/lottie/${entry.key}');
    outFile.writeAsStringSync(jsonStr);
    stdout.writeln('Generated ${entry.key} (${jsonStr.length} bytes)');
  }
}

Map<String, dynamic> _doc(
  String name,
  List<Map<String, dynamic>> layers, {
  int op = 60,
}) =>
    {
      'v': '5.7.4',
      'fr': 30,
      'ip': 0,
      'op': op,
      'w': 120,
      'h': 120,
      'nm': name,
      'ddd': 0,
      'assets': [],
      'layers': layers,
    };

Map<String, dynamic> _animVal(dynamic v) => {'a': 0, 'k': v};

Map<String, dynamic> _kfList(List<Map<String, dynamic>> kfs) => {'a': 1, 'k': kfs};

Map<String, dynamic> _kf(int t, List<num> s, List<num> e, {bool hold = false}) => {
      't': t,
      's': s,
      if (!hold) 'e': e,
      'i': {'x': [0.42], 'y': [1]},
      'o': {'x': [0.58], 'y': [0]},
    };

Map<String, dynamic> _shapeLayer({
  required int ind,
  required String nm,
  required List<Map<String, dynamic>> shapes,
  required dynamic pos,
  required dynamic scale,
  required dynamic opacity,
  dynamic rotation,
  int ip = 0,
  int op = 60,
}) =>
    {
      'ddd': 0,
      'ind': ind,
      'ty': 4,
      'nm': nm,
      'sr': 1,
      'ks': {
        'o': opacity,
        'r': rotation ?? _animVal(0),
        'p': pos,
        'a': _animVal([0, 0, 0]),
        's': scale,
      },
      'ao': 0,
      'shapes': shapes,
      'ip': ip,
      'op': op,
      'st': 0,
      'bm': 0,
    };

Map<String, dynamic> _heartGroup(List<num> rgba, {double scaleFactor = 1.0}) => {
      'ty': 'gr',
      'nm': 'heart',
      'it': [
        {
          'ty': 'sh',
          'ks': _animVal({
            'c': true,
            'v': [
              [0 * scaleFactor, 11 * scaleFactor],
              [-14 * scaleFactor, -1 * scaleFactor],
              [-8 * scaleFactor, -13 * scaleFactor],
              [0 * scaleFactor, -5 * scaleFactor],
              [8 * scaleFactor, -13 * scaleFactor],
              [14 * scaleFactor, -1 * scaleFactor],
            ],
            'i': [
              [0, 0],
              [-3 * scaleFactor, 6 * scaleFactor],
              [-5 * scaleFactor, 0],
              [-2 * scaleFactor, -5 * scaleFactor],
              [-5 * scaleFactor, -4 * scaleFactor],
              [3 * scaleFactor, 6 * scaleFactor],
            ],
            'o': [
              [-3 * scaleFactor, -2 * scaleFactor],
              [-2 * scaleFactor, -7 * scaleFactor],
              [5 * scaleFactor, 0],
              [2 * scaleFactor, -5 * scaleFactor],
              [5 * scaleFactor, 0],
              [0, 3 * scaleFactor],
            ],
          }),
        },
        {'ty': 'fl', 'c': _animVal(rgba), 'o': _animVal(100), 'r': 1},
        {
          'ty': 'tr',
          'p': _animVal([0, 0]),
          'a': _animVal([0, 0]),
          's': _animVal([100, 100]),
          'r': _animVal(0),
          'o': _animVal(100),
        },
      ],
    };

Map<String, dynamic> _starGroup(List<num> rgba, double r, double ir) => {
      'ty': 'gr',
      'nm': 'star',
      'it': [
        {
          'ty': 'sh',
          'ks': _animVal({
            'c': true,
            'v': [
              [0, -r],
              [ir, -ir],
              [r, 0],
              [ir, ir],
              [0, r],
              [-ir, ir],
              [-r, 0],
              [-ir, -ir],
            ],
            'i': List.generate(8, (_) => [0, 0]),
            'o': List.generate(8, (_) => [0, 0]),
          }),
        },
        {'ty': 'fl', 'c': _animVal(rgba), 'o': _animVal(100), 'r': 1},
        {
          'ty': 'tr',
          'p': _animVal([0, 0]),
          'a': _animVal([0, 0]),
          's': _animVal([100, 100]),
          'r': _animVal(0),
          'o': _animVal(100),
        },
      ],
    };

Map<String, dynamic> _circleGroup(
  List<num> rgba,
  num size, {
  bool stroke = false,
  num strokeWidth = 3,
}) =>
    {
      'ty': 'gr',
      'nm': 'circle',
      'it': [
        {
          'ty': 'el',
          'd': 1,
          's': _animVal([size, size]),
          'p': _animVal([0, 0]),
        },
        stroke
            ? {
                'ty': 'st',
                'c': _animVal(rgba),
                'o': _animVal(100),
                'w': _animVal(strokeWidth),
                'lc': 2,
                'lj': 2,
              }
            : {'ty': 'fl', 'c': _animVal(rgba), 'o': _animVal(100), 'r': 1},
        {
          'ty': 'tr',
          'p': _animVal([0, 0]),
          'a': _animVal([0, 0]),
          's': _animVal([100, 100]),
          'r': _animVal(0),
          'o': _animVal(100),
        },
      ],
    };

Map<String, dynamic> _buildHearts() {
  const lavender = [0.588, 0.506, 0.851, 1];
  const blush = [0.957, 0.647, 0.769, 1];
  const cream = [0.96, 0.95, 1.0, 1];

  return _doc('hearts', [
    _shapeLayer(
      ind: 1,
      nm: 'heart_center',
      shapes: [_heartGroup(lavender, scaleFactor: 1.15)],
      pos: _kfList([
        _kf(0, [60, 88, 0], [56, 56, 0]),
        _kf(30, [56, 56, 0], [60, 26, 0]),
        _kf(60, [60, 26, 0], [60, 26, 0], hold: true),
      ]),
      scale: _kfList([
        _kf(0, [40, 40, 100], [110, 110, 100]),
        _kf(30, [110, 110, 100], [75, 75, 100]),
        _kf(60, [75, 75, 100], [75, 75, 100], hold: true),
      ]),
      opacity: _kfList([
        _kf(0, [0], [100]),
        _kf(15, [100], [100]),
        _kf(40, [100], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
    ),
    _shapeLayer(
      ind: 2,
      nm: 'heart_right',
      shapes: [_heartGroup(blush, scaleFactor: 0.85)],
      pos: _kfList([
        _kf(0, [82, 92, 0], [88, 62, 0]),
        _kf(30, [88, 62, 0], [78, 28, 0]),
        _kf(60, [78, 28, 0], [78, 28, 0], hold: true),
      ]),
      scale: _kfList([
        _kf(0, [30, 30, 100], [95, 95, 100]),
        _kf(35, [95, 95, 100], [65, 65, 100]),
        _kf(60, [65, 65, 100], [65, 65, 100], hold: true),
      ]),
      opacity: _kfList([
        _kf(0, [0], [95]),
        _kf(20, [95], [95]),
        _kf(45, [95], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
    ),
    _shapeLayer(
      ind: 3,
      nm: 'sparkle_left',
      shapes: [_starGroup(cream, 9, 3)],
      pos: _kfList([
        _kf(0, [34, 82, 0], [28, 48, 0]),
        _kf(60, [28, 48, 0], [34, 24, 0]),
      ]),
      scale: _kfList([
        _kf(0, [20, 20, 100], [110, 110, 100]),
        _kf(30, [110, 110, 100], [25, 25, 100]),
        _kf(60, [25, 25, 100], [25, 25, 100], hold: true),
      ]),
      opacity: _kfList([
        _kf(0, [0], [90]),
        _kf(25, [90], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
      rotation: _kfList([
        _kf(0, [0], [90]),
        _kf(60, [90], [90], hold: true),
      ]),
    ),
  ]);
}

Map<String, dynamic> _buildHugTakeover() {
  const lavender = [0.588, 0.506, 0.851, 1];
  const blush = [0.957, 0.647, 0.769, 1];
  const cream = [0.96, 0.95, 1.0, 1];

  return _doc('hug_takeover', [
    _shapeLayer(
      ind: 1,
      nm: 'outer_ring',
      shapes: [_circleGroup(lavender, 80, stroke: true, strokeWidth: 4)],
      pos: _animVal([60, 60, 0]),
      scale: _kfList([
        _kf(0, [30, 30, 100], [130, 130, 100]),
        _kf(60, [130, 130, 100], [130, 130, 100], hold: true),
      ]),
      opacity: _kfList([
        _kf(0, [90], [0]),
        _kf(50, [0], [0], hold: true),
      ]),
    ),
    _shapeLayer(
      ind: 2,
      nm: 'inner_ring',
      shapes: [_circleGroup(blush, 58, stroke: true, strokeWidth: 3.5)],
      pos: _animVal([60, 60, 0]),
      scale: _kfList([
        _kf(10, [25, 25, 100], [125, 125, 100]),
        _kf(60, [125, 125, 100], [125, 125, 100], hold: true),
      ]),
      opacity: _kfList([
        _kf(10, [85], [0]),
        _kf(55, [0], [0], hold: true),
      ]),
    ),
    _shapeLayer(
      ind: 3,
      nm: 'embrace_heart',
      shapes: [_heartGroup(lavender, scaleFactor: 1.5)],
      pos: _animVal([60, 62, 0]),
      scale: _kfList([
        _kf(0, [65, 65, 100], [125, 125, 100]),
        _kf(28, [125, 125, 100], [95, 95, 100]),
        _kf(45, [95, 95, 100], [112, 112, 100]),
        _kf(60, [112, 112, 100], [112, 112, 100], hold: true),
      ]),
      opacity: _animVal(100),
    ),
    _shapeLayer(
      ind: 4,
      nm: 'glow_star',
      shapes: [_starGroup(cream, 10, 3.2)],
      pos: _animVal([86, 34, 0]),
      scale: _kfList([
        _kf(0, [30, 30, 100], [110, 110, 100]),
        _kf(30, [110, 110, 100], [30, 30, 100]),
        _kf(60, [30, 30, 100], [30, 30, 100], hold: true),
      ]),
      opacity: _kfList([
        _kf(0, [30], [100]),
        _kf(30, [100], [30]),
        _kf(60, [30], [30], hold: true),
      ]),
      rotation: _kfList([
        _kf(0, [0], [135]),
        _kf(60, [135], [135], hold: true),
      ]),
    ),
  ]);
}

Map<String, dynamic> _buildKissTakeover() {
  const blush = [0.957, 0.647, 0.769, 1];
  const lavender = [0.588, 0.506, 0.851, 1];
  const cream = [0.96, 0.95, 1.0, 1];

  return _doc('kiss_takeover', [
    _shapeLayer(
      ind: 1,
      nm: 'kiss_heart_main',
      shapes: [_heartGroup(blush, scaleFactor: 1.35)],
      pos: _kfList([
        _kf(0, [52, 68, 0], [54, 58, 0]),
        _kf(40, [54, 58, 0], [52, 46, 0]),
        _kf(60, [52, 46, 0], [52, 46, 0], hold: true),
      ]),
      scale: _kfList([
        _kf(0, [50, 50, 100], [125, 125, 100]),
        _kf(25, [125, 125, 100], [95, 95, 100]),
        _kf(60, [95, 95, 100], [95, 95, 100], hold: true),
      ]),
      opacity: _kfList([
        _kf(0, [15], [100]),
        _kf(45, [100], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
    ),
    _shapeLayer(
      ind: 2,
      nm: 'kiss_heart_companion',
      shapes: [_heartGroup(lavender, scaleFactor: 1.0)],
      pos: _kfList([
        _kf(0, [74, 56, 0], [78, 42, 0]),
        _kf(60, [78, 42, 0], [84, 24, 0]),
      ]),
      scale: _kfList([
        _kf(0, [35, 35, 100], [105, 105, 100]),
        _kf(35, [105, 105, 100], [60, 60, 100]),
        _kf(60, [60, 60, 100], [60, 60, 100], hold: true),
      ]),
      opacity: _kfList([
        _kf(0, [0], [100]),
        _kf(20, [100], [100]),
        _kf(50, [100], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
    ),
    _shapeLayer(
      ind: 3,
      nm: 'sparkle_1',
      shapes: [_starGroup(cream, 11, 3.5)],
      pos: _kfList([
        _kf(0, [60, 60, 0], [28, 34, 0]),
        _kf(60, [28, 34, 0], [24, 26, 0]),
      ]),
      scale: _kfList([
        _kf(0, [20, 20, 100], [115, 115, 100]),
        _kf(40, [115, 115, 100], [10, 10, 100]),
        _kf(60, [10, 10, 100], [10, 10, 100], hold: true),
      ]),
      opacity: _kfList([
        _kf(0, [0], [95]),
        _kf(25, [95], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
      rotation: _kfList([
        _kf(0, [0], [180]),
        _kf(60, [180], [180], hold: true),
      ]),
    ),
  ]);
}

Map<String, dynamic> _buildCheerUpTakeover() {
  const gold = [0.97, 0.80, 0.38, 1];
  const lavender = [0.588, 0.506, 0.851, 1];
  const teal = [0.22, 0.80, 0.72, 1];
  const blush = [0.957, 0.647, 0.769, 1];

  return _doc('cheer_up_takeover', [
    _shapeLayer(
      ind: 1,
      nm: 'sun_star_center',
      shapes: [_starGroup(gold, 22, 7)],
      pos: _animVal([60, 60, 0]),
      scale: _kfList([
        _kf(0, [40, 40, 100], [120, 120, 100]),
        _kf(30, [120, 120, 100], [85, 85, 100]),
        _kf(60, [85, 85, 100], [110, 110, 100]),
      ]),
      opacity: _animVal(100),
      rotation: _kfList([
        _kf(0, [0], [180]),
        _kf(60, [180], [180], hold: true),
      ]),
    ),
    _shapeLayer(
      ind: 2,
      nm: 'burst_left',
      shapes: [_starGroup(lavender, 11, 3.5)],
      pos: _kfList([
        _kf(0, [60, 60, 0], [26, 36, 0]),
        _kf(60, [26, 36, 0], [20, 28, 0]),
      ]),
      scale: _kfList([
        _kf(0, [15, 15, 100], [105, 105, 100]),
        _kf(50, [105, 105, 100], [25, 25, 100]),
        _kf(60, [25, 25, 100], [25, 25, 100], hold: true),
      ]),
      opacity: _kfList([
        _kf(0, [0], [100]),
        _kf(35, [100], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
    ),
    _shapeLayer(
      ind: 3,
      nm: 'burst_right',
      shapes: [_circleGroup(teal, 10)],
      pos: _kfList([
        _kf(0, [60, 60, 0], [94, 42, 0]),
        _kf(60, [94, 42, 0], [102, 54, 0]),
      ]),
      scale: _animVal([100, 100, 100]),
      opacity: _kfList([
        _kf(0, [0], [95]),
        _kf(35, [95], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
    ),
    _shapeLayer(
      ind: 4,
      nm: 'burst_bottom',
      shapes: [_heartGroup(blush, scaleFactor: 0.7)],
      pos: _kfList([
        _kf(0, [60, 60, 0], [82, 90, 0]),
        _kf(60, [82, 90, 0], [88, 98, 0]),
      ]),
      scale: _animVal([100, 100, 100]),
      opacity: _kfList([
        _kf(0, [0], [95]),
        _kf(35, [95], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
    ),
  ]);
}

Map<String, dynamic> _buildCloud() {
  const mist = [0.80, 0.84, 0.96, 1];
  const drop = [0.588, 0.68, 0.92, 1];

  return _doc('cloud', [
    _shapeLayer(
      ind: 1,
      nm: 'cloud_puff_left',
      shapes: [_circleGroup(mist, 34)],
      pos: _kfList([
        _kf(0, [46, 52, 0], [50, 50, 0]),
        _kf(30, [50, 50, 0], [46, 52, 0]),
        _kf(60, [46, 52, 0], [46, 52, 0], hold: true),
      ]),
      scale: _animVal([100, 100, 100]),
      opacity: _animVal(90),
    ),
    _shapeLayer(
      ind: 2,
      nm: 'cloud_puff_right',
      shapes: [_circleGroup(mist, 40)],
      pos: _kfList([
        _kf(0, [68, 50, 0], [72, 48, 0]),
        _kf(30, [72, 48, 0], [68, 50, 0]),
        _kf(60, [68, 50, 0], [68, 50, 0], hold: true),
      ]),
      scale: _animVal([100, 100, 100]),
      opacity: _animVal(95),
    ),
    _shapeLayer(
      ind: 3,
      nm: 'drop_1',
      shapes: [_circleGroup(drop, 8)],
      pos: _kfList([
        _kf(0, [50, 68, 0], [50, 98, 0]),
        _kf(60, [50, 98, 0], [50, 98, 0], hold: true),
      ]),
      scale: _animVal([80, 130, 100]),
      opacity: _kfList([
        _kf(0, [0], [85]),
        _kf(30, [85], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
    ),
    _shapeLayer(
      ind: 4,
      nm: 'drop_2',
      shapes: [_circleGroup(drop, 7)],
      pos: _kfList([
        _kf(15, [72, 68, 0], [72, 96, 0]),
        _kf(60, [72, 96, 0], [72, 96, 0], hold: true),
      ]),
      scale: _animVal([80, 130, 100]),
      opacity: _kfList([
        _kf(15, [0], [80]),
        _kf(40, [80], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
    ),
  ]);
}

Map<String, dynamic> _buildZzz() {
  const lavender = [0.76, 0.71, 0.96, 1];
  const cream = [0.96, 0.95, 1.0, 1];

  Map<String, dynamic> zGlyph(List<num> rgba, double s) => {
        'ty': 'gr',
        'nm': 'z_path',
        'it': [
          {
            'ty': 'sh',
            'ks': _animVal({
              'c': false,
              'v': [
                [-8 * s, -8 * s],
                [8 * s, -8 * s],
                [-8 * s, 8 * s],
                [8 * s, 8 * s],
              ],
              'i': List.generate(4, (_) => [0, 0]),
              'o': List.generate(4, (_) => [0, 0]),
            }),
          },
          {
            'ty': 'st',
            'c': _animVal(rgba),
            'o': _animVal(100),
            'w': _animVal(3.2 * s),
            'lc': 2,
            'lj': 2,
          },
          {
            'ty': 'tr',
            'p': _animVal([0, 0]),
            'a': _animVal([0, 0]),
            's': _animVal([100, 100]),
            'r': _animVal(0),
            'o': _animVal(100),
          },
        ],
      };

  return _doc('zzz', [
    _shapeLayer(
      ind: 1,
      nm: 'z_small',
      shapes: [zGlyph(lavender, 0.8)],
      pos: _kfList([
        _kf(0, [42, 86, 0], [52, 56, 0]),
        _kf(45, [52, 56, 0], [60, 26, 0]),
        _kf(60, [60, 26, 0], [60, 26, 0], hold: true),
      ]),
      scale: _kfList([
        _kf(0, [60, 60, 100], [100, 100, 100]),
        _kf(60, [100, 100, 100], [100, 100, 100], hold: true),
      ]),
      opacity: _kfList([
        _kf(0, [0], [95]),
        _kf(20, [95], [95]),
        _kf(50, [95], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
    ),
    _shapeLayer(
      ind: 2,
      nm: 'z_large',
      shapes: [zGlyph(cream, 1.1)],
      pos: _kfList([
        _kf(15, [62, 84, 0], [74, 48, 0]),
        _kf(60, [74, 48, 0], [82, 20, 0]),
      ]),
      scale: _kfList([
        _kf(15, [55, 55, 100], [105, 105, 100]),
        _kf(60, [105, 105, 100], [105, 105, 100], hold: true),
      ]),
      opacity: _kfList([
        _kf(15, [0], [90]),
        _kf(35, [90], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
    ),
  ]);
}

Map<String, dynamic> _buildSteam() {
  const steamCol = [0.95, 0.94, 0.99, 1];

  Map<String, dynamic> wisp(List<num> rgba, double xShift) => {
        'ty': 'gr',
        'nm': 'wisp',
        'it': [
          {
            'ty': 'sh',
            'ks': _animVal({
              'c': false,
              'v': [
                [xShift, 18],
                [xShift - 6, 4],
                [xShift + 6, -10],
                [xShift, -22],
              ],
              'i': List.generate(4, (_) => [0, 0]),
              'o': List.generate(4, (_) => [0, 0]),
            }),
          },
          {
            'ty': 'st',
            'c': _animVal(rgba),
            'o': _animVal(100),
            'w': _animVal(3.5),
            'lc': 2,
            'lj': 2,
          },
          {
            'ty': 'tr',
            'p': _animVal([0, 0]),
            'a': _animVal([0, 0]),
            's': _animVal([100, 100]),
            'r': _animVal(0),
            'o': _animVal(100),
          },
        ],
      };

  return _doc('steam', [
    _shapeLayer(
      ind: 1,
      nm: 'steam_left',
      shapes: [wisp(steamCol, -12)],
      pos: _kfList([
        _kf(0, [56, 86, 0], [60, 56, 0]),
        _kf(60, [60, 56, 0], [56, 26, 0]),
      ]),
      scale: _animVal([100, 100, 100]),
      opacity: _kfList([
        _kf(0, [0], [85]),
        _kf(25, [85], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
    ),
    _shapeLayer(
      ind: 2,
      nm: 'steam_right',
      shapes: [wisp(steamCol, 12)],
      pos: _kfList([
        _kf(10, [64, 88, 0], [60, 58, 0]),
        _kf(60, [60, 58, 0], [64, 28, 0]),
      ]),
      scale: _animVal([100, 100, 100]),
      opacity: _kfList([
        _kf(10, [0], [80]),
        _kf(35, [80], [0]),
        _kf(60, [0], [0], hold: true),
      ]),
    ),
  ]);
}

Map<String, dynamic> _buildSparkles() {
  const gold = [0.99, 0.87, 0.56, 1];
  const lavender = [0.588, 0.506, 0.851, 1];
  const cream = [0.96, 0.95, 1.0, 1];

  return _doc('sparkles', [
    _shapeLayer(
      ind: 1,
      nm: 'sparkle_main',
      shapes: [_starGroup(gold, 15, 5)],
      pos: _kfList([
        _kf(0, [58, 66, 0], [60, 56, 0]),
        _kf(30, [60, 56, 0], [58, 48, 0]),
        _kf(60, [58, 48, 0], [58, 66, 0]),
      ]),
      scale: _kfList([
        _kf(0, [70, 70, 100], [115, 115, 100]),
        _kf(30, [115, 115, 100], [75, 75, 100]),
        _kf(60, [75, 75, 100], [70, 70, 100]),
      ]),
      rotation: _kfList([
        _kf(0, [0], [18]),
        _kf(60, [18], [0]),
      ]),
      opacity: _kfList([
        _kf(0, [45], [100]),
        _kf(30, [100], [55]),
        _kf(60, [55], [45]),
      ]),
    ),
    _shapeLayer(
      ind: 2,
      nm: 'sparkle_top_right',
      shapes: [_starGroup(lavender, 10, 3.5)],
      pos: _kfList([
        _kf(10, [86, 46, 0], [88, 32, 0]),
        _kf(60, [88, 32, 0], [86, 46, 0]),
      ]),
      scale: _kfList([
        _kf(10, [40, 40, 100], [105, 105, 100]),
        _kf(40, [105, 105, 100], [50, 50, 100]),
        _kf(60, [50, 50, 100], [40, 40, 100]),
      ]),
      opacity: _kfList([
        _kf(10, [0], [95]),
        _kf(35, [95], [20]),
        _kf(60, [20], [0]),
      ]),
    ),
    _shapeLayer(
      ind: 3,
      nm: 'sparkle_left',
      shapes: [_starGroup(cream, 9, 3)],
      pos: _kfList([
        _kf(0, [34, 54, 0], [30, 40, 0]),
        _kf(60, [30, 40, 0], [34, 54, 0]),
      ]),
      scale: _kfList([
        _kf(0, [50, 50, 100], [100, 100, 100]),
        _kf(30, [100, 100, 100], [50, 50, 100]),
        _kf(60, [50, 50, 100], [50, 50, 100]),
      ]),
      opacity: _kfList([
        _kf(0, [25], [90]),
        _kf(30, [90], [25]),
        _kf(60, [25], [25]),
      ]),
    ),
  ]);
}
