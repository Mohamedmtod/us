import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/features/characters/data/outfit_recolor_service.dart';
import 'package:between_us/features/characters/presentation/character_renderer.dart';
import 'package:between_us/providers/character_scene_provider.dart';
import 'package:between_us/shared/animations/interaction_moment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Day 19 — Zero-Flicker Recolor & Sync Manifest Cache', () {
    testWidgets('CharacterSceneResolver.cachedManifestKeys populates synchronously after loadManifestKeys', (tester) async {
      final keys = await tester.runAsync(
        () => CharacterSceneResolver.loadManifestKeys(),
      );
      expect(keys, isNotNull);
      expect(keys, isNotEmpty);
      expect(CharacterSceneResolver.cachedManifestKeys, isNotNull);
      expect(CharacterSceneResolver.cachedManifestKeys, equals(keys));
    });

    testWidgets('RecoloredSceneImage with holdBlankWhileRecoloring never renders uncolored Image.asset while custom outfit is uncached', (tester) async {
      const customOutfit = OutfitColorSet(primary: Color(0xFF1F6F5B));
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(
            body: Center(
              child: RecoloredSceneImage(
                assetPath: 'assets/characters/rendered/boy_base.png',
                fallbackAsset: 'assets/characters/rendered/boy_base.png',
                width: 120,
                height: 120,
                boyOutfit: customOutfit,
                holdBlankWhileRecoloring: true,
              ),
            ),
          ),
        ),
      );

      // Should hold a SizedBox instead of flashing the uncolored Image.asset.
      expect(find.byType(Image), findsNothing);
      expect(find.byType(SizedBox), findsWidgets);
    });

    testWidgets('InteractionMomentStage stays on programmaticRow instead of flashing uncolored drawnSceneAsset while custom outfit is uncached', (tester) async {
      const customBoy = OutfitColorSet(primary: Color(0xFF1E40AF));
      const customGirl = OutfitColorSet(primary: Color(0xFFD96B98));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(
            body: Center(
              child: InteractionMomentStage(
                type: InteractionType.hug,
                kind: MomentKind.accept,
                animate: false,
                drawnSceneAsset: 'assets/characters/rendered/together_hug.png',
                boyOutfit: customBoy,
                girlOutfit: customGirl,
                boy: SizedBox(key: ValueKey('prog_boy'), width: 40, height: 40),
                girl: SizedBox(key: ValueKey('prog_girl'), width: 40, height: 40),
              ),
            ),
          ),
        ),
      );

      // While uncached recolor is pending, programmaticRow remains visible
      // and RecoloredSceneImage is NOT mounted yet.
      expect(find.byKey(const ValueKey('prog_boy')), findsOneWidget);
      expect(find.byKey(const ValueKey('prog_girl')), findsOneWidget);
      expect(find.byType(RecoloredSceneImage), findsNothing);

      // Clean up the 1500ms fallback timer cleanly.
      await tester.pump(const Duration(milliseconds: 1600));
    });
  });
}
