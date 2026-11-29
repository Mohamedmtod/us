import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/availability_ids.dart';
import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/data/models/couple_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/providers/character_scene_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Contract enums', () {
    test('ActivityId maps all frozen IDs and defaults unknown to relaxing', () {
      expect(ActivityId.fromId('studying'), ActivityId.studying);
      expect(ActivityId.fromId('at_work'), ActivityId.atWork);
      expect(ActivityId.fromId('working'), ActivityId.working);
      expect(ActivityId.fromId('break'), ActivityId.onBreak);
      expect(ActivityId.fromId('sleeping'), ActivityId.sleeping);
      expect(ActivityId.fromId('relaxing'), ActivityId.relaxing);
      expect(ActivityId.fromId('unknown'), ActivityId.relaxing);
    });

    test('MoodId, AvailabilityId, InteractionType map frozen IDs', () {
      expect(MoodId.fromId('missing_you'), MoodId.missingYou);
      expect(AvailabilityId.fromId('do_not_disturb'), AvailabilityId.doNotDisturb);
      expect(InteractionType.fromId('im_here'), InteractionType.imHere);
    });
  });

  group('UserProfile & Couple models', () {
    test('UserProfile parses and serializes optional birth_date', () {
      final profile = UserProfile.fromJson({
        'id': 'u1',
        'display_name': 'Mohamed',
        'avatar_type': 'boy',
        'birth_date': '2000-05-15',
        'hide_activity': false,
        'reduce_motion': true,
      });

      expect(profile.avatarType, AvatarType.boy);
      expect(profile.birthDate, DateTime(2000, 5, 15));
      expect(profile.reduceMotion, isTrue);
      expect(profile.toUpsertJson()['birth_date'], '2000-05-15');
    });

    test('UserProfile handles null birth_date cleanly', () {
      final profile = UserProfile.fromJson({
        'id': 'u2',
        'display_name': 'Tasbeeh',
        'avatar_type': 'girl',
        'birth_date': null,
      });

      expect(profile.avatarType, AvatarType.girl);
      expect(profile.birthDate, isNull);
      expect(profile.toUpsertJson()['birth_date'], isNull);
    });

    test('Couple detects pairing and partnerIdFor', () {
      final waiting = Couple.fromJson({
        'id': 'c1',
        'member_one': 'u1',
        'member_two': null,
        'invite_code': 'ABCD1234',
      });
      expect(waiting.isPaired, isFalse);
      expect(waiting.partnerIdFor('u1'), isNull);

      final paired = Couple.fromJson({
        'id': 'c1',
        'member_one': 'u1',
        'member_two': 'u2',
        'welcome_message': 'Welcome!',
      });
      expect(paired.isPaired, isTrue);
      expect(paired.partnerIdFor('u1'), 'u2');
      expect(paired.partnerIdFor('u2'), 'u1');
      expect(paired.partnerIdFor('u3'), isNull);
    });
  });

  group('CharacterSceneResolver 3-tier fallback', () {
    test('picks Tier 1 exact when present', () {
      final path = CharacterSceneResolver.resolveFromAvailableAssets(
        avatarType: AvatarType.boy,
        activity: ActivityId.studying,
        mood: MoodId.missingYou,
        availableAssets: {
          'assets/characters/rendered/boy_studying_missing_you.png',
          'assets/characters/rendered/boy_studying_normal.png',
          'assets/characters/rendered/boy_base.png',
        },
      );
      expect(path, 'assets/characters/rendered/boy_studying_missing_you.png');
    });

    test('falls back to Tier 2 activity_normal when exact missing', () {
      final path = CharacterSceneResolver.resolveFromAvailableAssets(
        avatarType: AvatarType.girl,
        activity: ActivityId.sleeping,
        mood: MoodId.happy,
        availableAssets: {
          'assets/characters/rendered/girl_sleeping_normal.png',
          'assets/characters/rendered/girl_base.png',
        },
      );
      expect(path, 'assets/characters/rendered/girl_sleeping_normal.png');
    });

    test('falls back to Tier 3 base when Tier 1 and 2 missing', () {
      final path = CharacterSceneResolver.resolveFromAvailableAssets(
        avatarType: AvatarType.boy,
        activity: ActivityId.atWork,
        mood: MoodId.calm,
        availableAssets: {
          'assets/characters/rendered/boy_base.png',
        },
      );
      expect(path, 'assets/characters/rendered/boy_base.png');
    });
  });
}
