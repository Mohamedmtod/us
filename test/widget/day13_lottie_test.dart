import 'dart:io';

import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/shared/animations/lottie_fx.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

void main() {
  test('all 7 bundled Lottie JSON files decode with keyframed layers and non-zero duration',
      () async {
    const files = <String>[
      'assets/lottie/hearts.json',
      'assets/lottie/hug_takeover.json',
      'assets/lottie/kiss_takeover.json',
      'assets/lottie/cheer_up_takeover.json',
      'assets/lottie/cloud.json',
      'assets/lottie/zzz.json',
      'assets/lottie/steam.json',
    ];

    for (final path in files) {
      final bytes = File(path).readAsBytesSync();
      expect(
        bytes.length,
        greaterThan(1500),
        reason: '$path should be a real keyframed composition, not a 676-byte placeholder',
      );
      final comp = await LottieComposition.fromBytes(bytes);
      expect(comp.layers, isNotEmpty, reason: '$path must contain layers');
      expect(
        comp.duration,
        greaterThan(Duration.zero),
        reason: '$path must have positive animation duration',
      );
    }
  });

  testWidgets('LottieFx decodes bundled asset and renders fallback cleanly on missing path',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(
          body: Column(
            children: [
              LottieFx(
                assetPath: 'assets/lottie/hearts.json',
                animate: true,
                size: 80,
              ),
              LottieFx(
                assetPath: 'assets/lottie/does_not_exist.json',
                animate: false,
                size: 56,
              ),
            ],
          ),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(LottieFx), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
