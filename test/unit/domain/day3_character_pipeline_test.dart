import 'dart:convert';

import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/providers/character_scene_provider.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryManifestBundle extends CachingAssetBundle {
  _MemoryManifestBundle(this._manifestJson);

  final String _manifestJson;

  @override
  Future<ByteData> load(String key) =>
      throw UnimplementedError('Unexpected binary load: $key');

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key == CharacterSceneResolver.manifestPath) {
      return _manifestJson;
    }
    throw StateError('Asset not found: $key');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Day 3 Manifest & 3-Tier Fallback', () {
    test('loads real assets/characters/manifest.json with all 22 keys', () async {
      final keys = await CharacterSceneResolver.loadManifestKeys();
      expect(keys.length, greaterThanOrEqualTo(22));
      const base22 = {
        'boy_base',
        'boy_studying_normal',
        'boy_studying_missing_you',
        'boy_at_work_normal',
        'boy_working_normal',
        'boy_break_happy',
        'boy_break_sad',
        'boy_sleeping_calm',
        'boy_sleeping_missing_you',
        'boy_relaxing_happy',
        'girl_base',
        'girl_studying_normal',
        'girl_studying_missing_you',
        'girl_at_work_normal',
        'girl_working_normal',
        'girl_break_happy',
        'girl_break_sad',
        'girl_sleeping_calm',
        'girl_sleeping_missing_you',
        'girl_relaxing_happy',
        'together_studying',
        'together_sleeping',
      };
      expect(keys, containsAll(base22));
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

      // Tier 2 smart fallback: girl_break_upset -> girl_break_sad (never base!)
      expect(
        CharacterSceneResolver.resolveAssetFromManifestKeys(
          avatarType: AvatarType.girl,
          activity: ActivityId.onBreak,
          mood: MoodId.upset,
          manifestKeys: keys,
        ),
        'assets/characters/rendered/girl_break_sad.png',
      );

      // Tier 3: when activity scenes are absent -> falls back to girl_base
      expect(
        CharacterSceneResolver.resolveAssetFromManifestKeys(
          avatarType: AvatarType.girl,
          activity: ActivityId.onBreak,
          mood: MoodId.upset,
          manifestKeys: const {'girl_base'},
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

    test('resolves optional gesture moment assets and maps moment kinds',
        () async {
      expect(
        CharacterSceneResolver.gestureNameForMoment(
          type: InteractionType.kiss,
          variant: KissVariant.cheek,
          isReject: false,
        ),
        'kiss_cheek',
      );
      expect(
        CharacterSceneResolver.gestureNameForMoment(
          type: InteractionType.kiss,
          variant: KissVariant.head,
          isReject: false,
        ),
        'kiss_head',
      );
      expect(
        CharacterSceneResolver.gestureNameForMoment(
          type: InteractionType.hug,
          isReject: false,
        ),
        'hug',
      );
      expect(
        CharacterSceneResolver.gestureNameForMoment(
          type: InteractionType.kiss,
          variant: KissVariant.cheek,
          isReject: true,
        ),
        'sad',
      );
      expect(
        CharacterSceneResolver.gestureNameForMoment(
          type: InteractionType.cheerUp,
          isReject: false,
        ),
        isNull,
      );

      // Repo manifest now includes all 4 drawn gesture PNGs.
      for (final gesture in ['kiss_cheek', 'kiss_head', 'hug', 'sad']) {
        expect(
          await CharacterSceneResolver.resolveGestureAsset(gesture),
          'assets/characters/rendered/together_$gesture.png',
        );
      }

      // Empty manifest falls back to null when no gesture PNGs are registered.
      final emptyBundle = _MemoryManifestBundle(
        jsonEncode({'version': 1, 'scenes': []}),
      );
      expect(
        await CharacterSceneResolver.resolveGestureAsset(
          'hug',
          bundle: emptyBundle,
        ),
        isNull,
      );

      final customBundle = _MemoryManifestBundle(
        jsonEncode({
          'version': 1,
          'scenes': [
            {'key': 'together_kiss_cheek'},
            {'key': 'together_kiss_head'},
            {'key': 'together_hug'},
            {'key': 'together_sad'},
          ],
        }),
      );
      for (final gesture in ['kiss_cheek', 'kiss_head', 'hug', 'sad']) {
        expect(
          await CharacterSceneResolver.resolveGestureAsset(
            gesture,
            bundle: customBundle,
          ),
          'assets/characters/rendered/together_$gesture.png',
        );
      }
      expect(
        await CharacterSceneResolver.resolveGestureAsset(
          'unknown',
          bundle: customBundle,
        ),
        isNull,
      );
    });
  });
}
