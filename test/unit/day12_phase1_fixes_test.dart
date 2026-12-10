import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/availability_ids.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/core/localization/l10n/app_localizations_ar.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/features/home/presentation/widgets/status_selectors.dart';
import 'package:between_us/providers/character_scene_provider.dart';

void main() {
  group('Phase 1 — 36/36 smart activity fallback', () {
    late Set<String> manifestKeys;

    setUpAll(() {
      final raw = File('assets/characters/manifest.json').readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      manifestKeys = (decoded['scenes'] as List<dynamic>)
          .map((e) => (e as Map<String, dynamic>)['key'] as String)
          .toSet();
    });

    test('all 36/36 activity x mood combos resolve to an activity scene (never base) for both avatars', () {
      for (final avatar in AvatarType.values) {
        for (final activity in ActivityId.values) {
          for (final mood in MoodId.values) {
            final asset = CharacterSceneResolver.resolveAssetFromManifestKeys(
              avatarType: avatar,
              activity: activity,
              mood: mood,
              manifestKeys: manifestKeys,
            );
            expect(
              asset,
              isNot(endsWith('${avatar.id}_base.png')),
              reason:
                  '${avatar.id} + ${activity.id} + ${mood.id} unexpectedly fell back to base ($asset)',
            );
            expect(
              asset,
              contains('${avatar.id}_${activity.id}_'),
              reason:
                  '${avatar.id} + ${activity.id} + ${mood.id} should match activity ${activity.id}, got $asset',
            );
          }
        }
      }
    });

    test('specific reported combinations resolve accurately', () {
      expect(
        CharacterSceneResolver.resolveAssetFromManifestKeys(
          avatarType: AvatarType.boy,
          activity: ActivityId.sleeping,
          mood: MoodId.upset,
          manifestKeys: manifestKeys,
        ),
        'assets/characters/rendered/boy_sleeping_calm.png',
      );
      expect(
        CharacterSceneResolver.resolveAssetFromManifestKeys(
          avatarType: AvatarType.girl,
          activity: ActivityId.sleeping,
          mood: MoodId.sad,
          manifestKeys: manifestKeys,
        ),
        'assets/characters/rendered/girl_sleeping_calm.png',
      );
      expect(
        CharacterSceneResolver.resolveAssetFromManifestKeys(
          avatarType: AvatarType.boy,
          activity: ActivityId.onBreak,
          mood: MoodId.upset,
          manifestKeys: manifestKeys,
        ),
        'assets/characters/rendered/boy_break_sad.png',
      );
      expect(
        CharacterSceneResolver.resolveAssetFromManifestKeys(
          avatarType: AvatarType.boy,
          activity: ActivityId.onBreak,
          mood: MoodId.normal,
          manifestKeys: manifestKeys,
        ),
        'assets/characters/rendered/boy_break_happy.png',
      );
      expect(
        CharacterSceneResolver.resolveAssetFromManifestKeys(
          avatarType: AvatarType.boy,
          activity: ActivityId.relaxing,
          mood: MoodId.normal,
          manifestKeys: manifestKeys,
        ),
        'assets/characters/rendered/boy_relaxing_happy.png',
      );
    });
  });

  group('Phase 1 — Android Widget static R.drawable map guard', () {
    test('every core scene key in manifest.json is statically referenced in BetweenUsWidgetHelper.kt', () {
      final raw = File('assets/characters/manifest.json').readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      const gestureKeys = {
        'together_kiss_cheek',
        'together_kiss_head',
        'together_hug',
        'together_sad',
      };
      final coreKeys = (decoded['scenes'] as List<dynamic>)
          .map((e) => (e as Map<String, dynamic>)['key'] as String)
          .where((k) => !gestureKeys.contains(k))
          .toList();

      expect(coreKeys.length, 22);

      final kotlinSource = File(
        'android/app/src/main/kotlin/com/betweenus/between_us/widget/BetweenUsWidgetHelper.kt',
      ).readAsStringSync();

      for (final key in coreKeys) {
        expect(
          kotlinSource,
          contains('R.drawable.$key'),
          reason:
              'BetweenUsWidgetHelper.kt must statically reference R.drawable.$key so AAPT retains it in Release APKs',
        );
      }
      expect(
        kotlinSource,
        isNot(contains('getIdentifier(')),
        reason: 'Dynamic getIdentifier fails under AAPT resource pruning in Release APKs',
      );
    });
  });

  group('Phase 1 — Natural Egyptian avatar-aware copy', () {
    test('Boy and Girl receive personalized Egyptian labels', () {
      final ar = AppLocalizationsAr();

      expect(localizedActivity(ar, ActivityId.atWork, avatarType: AvatarType.boy), 'في الشغل');
      expect(localizedActivity(ar, ActivityId.atWork, avatarType: AvatarType.girl), 'في الجامعة');
      expect(localizedActivity(ar, ActivityId.working, avatarType: AvatarType.boy), 'شغال على حاجة');
      expect(localizedActivity(ar, ActivityId.working, avatarType: AvatarType.girl), 'مشغولة في البيت');
      expect(localizedActivity(ar, ActivityId.relaxing, avatarType: AvatarType.boy), 'رايق');
      expect(localizedActivity(ar, ActivityId.relaxing, avatarType: AvatarType.girl), 'رايقة');
      expect(localizedMood(ar, MoodId.missingYou, avatarType: AvatarType.boy), 'وحشتيني');
      expect(localizedMood(ar, MoodId.missingYou, avatarType: AvatarType.girl), 'وحشتني');
      expect(localizedAvailability(ar, AvailabilityId.available, avatarType: AvatarType.boy), 'فاضي');
      expect(localizedAvailability(ar, AvailabilityId.available, avatarType: AvatarType.girl), 'فاضية');

      // Consistent naming rule (ADR-ENV-17): base = boy subject/speaker, _girl = girl subject/speaker
      expect(ar.statusPartnerEmpty, 'لسه محطش حالة');
      expect(ar.statusPartnerEmpty_girl, 'لسه محطتش حالة');
      expect(ar.mood_missing_you, 'وحشتيني');
      expect(ar.mood_missing_you_girl, 'وحشتني');
      expect(ar.notesQuickPick3, 'اشربي مية 💧');
      expect(ar.notesQuickPick3_girl, 'اشرب مية 💧');
      expect(ar.interactionAcceptedBanner('Mohamed'), 'Mohamed قبل 🤍');
      expect(ar.interactionAcceptedBanner_girl('Tasbeeh'), 'Tasbeeh قبلت 🤍');

      // Guard against inverted `_boy` key suffixes in ARB files
      final arMap = jsonDecode(
        File('lib/core/localization/l10n/app_messages_ar.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      final enMap = jsonDecode(
        File('lib/core/localization/l10n/app_messages_en.arb').readAsStringSync(),
      ) as Map<String, dynamic>;
      final arKeys = arMap.keys.where((k) => !k.startsWith('@')).toSet();
      final enKeys = enMap.keys.where((k) => !k.startsWith('@')).toSet();
      expect(arKeys, equals(enKeys), reason: 'AR and EN ARB keys must stay in exact parity');
      expect(
        arKeys.where((k) => k.endsWith('_boy')),
        isEmpty,
        reason: 'Use base = boy, _girl = girl naming (ADR-ENV-17); no _boy suffixes',
      );
    });
  });
}
