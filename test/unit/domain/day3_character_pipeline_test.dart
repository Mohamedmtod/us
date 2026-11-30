import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/providers/character_scene_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Day 3 Manifest & 3-Tier Fallback', () {
    test('loads real assets/characters/manifest.json with all 22 keys', () async {
      final keys = await CharacterSceneResolver.loadManifestKeys();
      expect(keys, hasLength(22));
      expect(keys, contains('boy_studying_missing_you'));
      expect(keys, contains('girl_sleeping_calm'));
      expect(keys, contains('together_studying'));
      expect(keys, contains('together_sleeping'));
    });

    test('resolves Tier 1 exact -> Tier 2 activity_normal -> Tier 3 base', () async {
      final keys = await CharacterSceneResolver.loadManifestKeys();

      // Tier 1: exact exists
      expect(
        CharacterSceneResolver.resolveAssetFromManifestKeys(
          avatarType: AvatarType.boy,
          activity: ActivityId.studying,
          mood: MoodId.missingYou,
          manifestKeys: keys,
        ),
        'assets/characters/rendered/boy_studying_missing_you.png',
      );

      // Tier 2: boy_studying_happy absent -> falls back to boy_studying_normal
      expect(
        CharacterSceneResolver.resolveAssetFromManifestKeys(
          avatarType: AvatarType.boy,
          activity: ActivityId.studying,
          mood: MoodId.happy,
          manifestKeys: keys,
        ),
        'assets/characters/rendered/boy_studying_normal.png',
      );

      // Tier 3: girl_break_upset & girl_break_normal absent -> falls back to girl_base
      expect(
        CharacterSceneResolver.resolveAssetFromManifestKeys(
          avatarType: AvatarType.girl,
          activity: ActivityId.onBreak,
          mood: MoodId.upset,
          manifestKeys: keys,
        ),
        'assets/characters/rendered/girl_base.png',
      );
    });

    test('resolves Together Mode scene only when both partners match supported key', () async {
      final keys = await CharacterSceneResolver.loadManifestKeys();

      expect(
        CharacterSceneResolver.resolveTogetherAsset(
          myActivity: ActivityId.studying,
          partnerActivity: ActivityId.studying,
          manifestKeys: keys,
        ),
        'assets/characters/rendered/together_studying.png',
      );

      expect(
        CharacterSceneResolver.resolveTogetherAsset(
          myActivity: ActivityId.sleeping,
          partnerActivity: ActivityId.sleeping,
          manifestKeys: keys,
        ),
        'assets/characters/rendered/together_sleeping.png',
      );

      expect(
        CharacterSceneResolver.resolveTogetherAsset(
          myActivity: ActivityId.studying,
          partnerActivity: ActivityId.relaxing,
          manifestKeys: keys,
        ),
        isNull,
      );

      expect(
        CharacterSceneResolver.resolveTogetherAsset(
          myActivity: ActivityId.onBreak,
          partnerActivity: ActivityId.onBreak,
          manifestKeys: keys,
        ),
        isNull,
      );
    });
  });
}
