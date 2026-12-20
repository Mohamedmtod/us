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
  group('Phase 1 — 48/48 smart activity fallback', () {
    late Set<String> manifestKeys;

    setUpAll(() {
      final raw = File('assets/characters/manifest.json').readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      manifestKeys = (decoded['scenes'] as List<dynamic>)
          .map((e) => (e as Map<String, dynamic>)['key'] as String)
          .toSet();
    });

    test('all 48/48 activity x mood combos resolve to an activity scene (never base) for both avatars', () {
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
            if (activity != ActivityId.coding &&
                activity != ActivityId.homework) {
              expect(
                asset,
                contains('${avatar.id}_${activity.id}_'),
                reason:
                    '${avatar.id} + ${activity.id} + ${mood.id} should match activity ${activity.id}, got $asset',
              );
            }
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
      expect(
        CharacterSceneResolver.resolveAssetFromManifestKeys(
          avatarType: AvatarType.boy,
          activity: ActivityId.coding,
          mood: MoodId.normal,
          manifestKeys: manifestKeys,
        ),
        'assets/characters/rendered/boy_coding_normal.png',
      );
      expect(
        CharacterSceneResolver.resolveAssetFromManifestKeys(
          avatarType: AvatarType.girl,
          activity: ActivityId.coding,
          mood: MoodId.normal,
          manifestKeys: manifestKeys,
        ),
        'assets/characters/rendered/girl_coding_normal.png',
      );
      expect(
        CharacterSceneResolver.resolveAssetFromManifestKeys(
          avatarType: AvatarType.girl,
          activity: ActivityId.homework,
          mood: MoodId.normal,
          manifestKeys: manifestKeys,
        ),
        'assets/characters/rendered/girl_homework_normal.png',
      );
    });
  });

  group('Phase 1 — Android Widget static R.drawable map guard', () {
    test('every core scene key in manifest.json is statically referenced in BetweenUsWidgetHelper.kt', () {
      final raw = File('assets/characters/manifest.json').readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      const gestureKeys = {
        'together_kiss_cheek',
        'together_kiss_cheek_girl',
        'together_kiss_head',
        'together_kiss_head_girl',
        'together_hug',
        'together_sad',
        'together_im_here',
      };
      final coreKeys = (decoded['scenes'] as List<dynamic>)
          .map((e) => (e as Map<String, dynamic>)['key'] as String)
          .where((k) => !gestureKeys.contains(k))
          .toList();

      expect(coreKeys.length, 25);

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
      for (final g in gestureKeys) {
        expect(
          kotlinSource,
          contains('R.drawable.$g'),
          reason:
              'BetweenUsWidgetHelper.kt must statically reference gesture R.drawable.$g for ADR-ENV-20 interactive widgets',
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
      expect(localizedActivity(ar, ActivityId.working, avatarType: AvatarType.girl), 'بنضّف البيت');
      expect(localizedActivity(ar, ActivityId.coding, avatarType: AvatarType.boy), 'ببرمج');
      expect(localizedActivity(ar, ActivityId.coding, avatarType: AvatarType.girl), 'ببرمج');
      expect(localizedActivity(ar, ActivityId.homework, avatarType: AvatarType.girl), 'بكتب واجبات');
      expect(localizedActivity(ar, ActivityId.relaxing, avatarType: AvatarType.boy), 'رايق');
      expect(localizedActivity(ar, ActivityId.relaxing, avatarType: AvatarType.girl), 'رايقة');
      expect(localizedMood(ar, MoodId.missingYou, avatarType: AvatarType.boy), 'وحشتيني');
      expect(localizedMood(ar, MoodId.missingYou, avatarType: AvatarType.girl), 'وحشتني');
      expect(localizedAvailability(ar, AvailabilityId.available, avatarType: AvatarType.boy), 'فاضي');
      expect(localizedAvailability(ar, AvailabilityId.available, avatarType: AvatarType.girl), 'فاضية');

      // Consistent naming rule (ADR-ENV-18 + ADR-ENV-19): base = boy subject/speaker, _girl = girl subject/speaker
      expect(ar.statusPartnerEmpty, 'لسه محطش حالة');
      expect(ar.statusPartnerEmpty_girl, 'لسه محطتش حالة');
      expect(ar.mood_missing_you, 'وحشتيني');
      expect(ar.mood_missing_you_girl, 'وحشتني');
      expect(ar.notesQuickPick1, 'وحشتيني 🤍');
      expect(ar.notesQuickPick1_girl, 'وحشتني 🤍');
      expect(ar.notesQuickPick3, 'اشربي مية 💧');
      expect(ar.notesQuickPick3_girl, 'اشرب مية 💧');
      expect(ar.notesQuickPick4, 'مبسوط إنك في حياتي');
      expect(ar.notesQuickPick4_girl, 'مبسوطة إنك في حياتي');
      expect(ar.statusActivityTitle, 'بعمل إيه');
      expect(ar.statusActivityTitle_girl, 'بتعملي إيه');
      expect(ar.preset_free_label, 'فاضي');
      expect(ar.preset_free_label_girl, 'فاضية');
      expect(ar.pairingTitle, 'نربط حساباتنا 🤍');
      expect(ar.errorEmailNotConfirmed, 'لازم تأكيد الحساب من الإيميل الأول');
      expect(ar.errorInviteExpired, 'الكود ده انتهت صلاحيته، لازم كود جديد');
      expect(ar.errorProfileFirst, 'لازم استكمال الملف الشخصي الأول');
      expect(ar.sweetJarDeleteConfirm, 'حذف الرسالة دي من برطمان الكلام الحلو؟');
      expect(ar.sweetJarEmpty, 'برطمان كلامنا الحلو مستني أول رسالة مننا 🤍');
      expect(
        ar.settingsUnpairConfirm,
        'نفك الربط دلوقتي؟ نقدر نربط تاني في أي وقت.',
      );
      expect(ar.settingsDeleteConfirm, 'حذف الحساب وكل البيانات نهائياً؟');
      expect(ar.welcomeEnvelopeEnterSpace, 'يلا على مساحتنا 🤍');
      expect(ar.notesEmpty, 'مفيش رسايل صغيرة لسه 🤍');
      expect(ar.interactionAcceptedBanner('Mohamed'), 'Mohamed قبل 🤍');
      expect(ar.interactionAcceptedBanner_girl('Tasbeeh'), 'Tasbeeh قبلت 🤍');

      // Guard 1: Zero `_boy` key suffixes + strict AR/EN parity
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
        reason: 'Use base = boy, _girl = girl naming (ADR-ENV-18); no _boy suffixes',
      );

      // Guard 2 (explicit classification gate):
      // Every non-`_girl` key in `app_messages_ar.arb` MUST either:
      //   (a) have an explicit `${key}_girl` twin, OR
      //   (b) be listed in `kReviewedNeutralArbKeys` after human review.
      // This prevents newly added masculine-addressed keys from slipping in silently
      // without claiming automated NLP grammar detection.
      const kReviewedNeutralArbKeys = <String>{
        'activity_break',
        'activity_studying',
        'settingsWidget',
        'settingsWidgetSubtitle',
        'widgetAnimEnabled',
        'widgetAnimEnabledSubtitle',
        'widgetContentSection',
        'widgetCustomThemeLabel',
        'widgetFollowAppTheme',
        'widgetFollowAppThemeSubtitle',
        'widgetPinButton',
        'widgetPinRequested',
        'widgetPinUnsupported',
        'widgetPreviewDisclaimer',
        'widgetSettingsTitle',
        'widgetShowAvailability',
        'widgetShowLabels',
        'widgetShowNote',
        'widgetShowSync',
        'widgetSizeMedium',
        'widgetSizeSmall',
        'appearanceAzureBreeze',
        'appearanceAzureBreezeSubtitle',
        'appearanceDark',
        'appearanceDarkSubtitle',
        'appearanceLight',
        'appearanceLightSubtitle',
        'appearanceMochaNight',
        'appearanceMochaNightSubtitle',
        'appearanceModernTwilight',
        'appearanceModernTwilightSubtitle',
        'appearanceOceanNight',
        'appearanceOceanNightSubtitle',
        'appearancePeachGlow',
        'appearancePeachGlowSubtitle',
        'appearanceRoyalNavy',
        'appearanceRoyalNavySubtitle',
        'appearanceSageMorning',
        'appearanceSageMorningSubtitle',
        'appearanceSectionDark',
        'appearanceSectionLight',
        'appearanceVelvetRose',
        'appearanceVelvetRoseSubtitle',
        'appearanceWarmIvory',
        'appearanceWarmIvorySubtitle',
        'appSubtitle',
        'appTitle',
        'authEmailConfirmNotice',
        'authEmailLabel',
        'authForgotPassword',
        'authLoginButton',
        'authLoginTitle',
        'authPasswordLabel',
        'authResetPasswordHint',
        'authResetPasswordSend',
        'authResetPasswordSent',
        'authResetPasswordTitle',
        'authSignupButton',
        'authSignupTitle',
        'authSwitchToLogin',
        'authSwitchToSignup',
        'availability_reply_later',
        'button_accept_request',
        'button_decline_request',
        'button_delete',
        'button_edit',
        'button_reply',
        'button_reply_back',
        'button_send',
        'button_skip',
        'cancel',
        'characterBoyLabel',
        'characterGirlLabel',
        'error_offline',
        'error_sync_failed',
        'errorAlreadyPaired',
        'errorCoupleFull',
        'errorEmailNotConfirmed',
        'errorEmailTaken',
        'errorInvalidCredentials',
        'errorInvalidEmail',
        'errorInviteExpired',
        'errorInviteInvalid',
        'errorProfileFirst',
        'errorSessionExpired',
        'errorWeakPassword',
        'homeDay1Banner',
        'homeDay1Title',
        'homePairedWith',
        'interaction_hug',
        'interaction_im_here',
        'interaction_kiss',
        'interactionActionImHere',
        'interactionActionSent',
        'interactionSendBack',
        'interactionDetailTitle',
        'interactionRequestExpired',
        'kissVariantCheek',
        'kissVariantHead',
        'mood_normal',
        'notesEmpty',
        'notesQuickPick2',
        'notesSectionTitle',
        'quickNotesManageTitle',
        'quickNotesAddHint',
        'quickNotesAddButton',
        'quickNotesEditTitle',
        'quickNotesSaveButton',
        'quickNotesResetButton',
        'quickNotesManageTooltip',
        'notificationsChannelAndroid',
        'notificationsChannelIos',
        'notificationsInteractionsTitle',
        'notificationsNotesTitle',
        'notificationsStatusTitle',
        'onboardingBirthDateClear',
        'onboardingBirthDateLabel',
        'onboardingBirthDatePick',
        'onboardingCharacterTitle',
        'onboardingContinue',
        'onboardingNameHint',
        'onboardingNameTitle',
        'outfitColorsTitle',
        'outfitCustomHexLabel',
        'outfitHexHint',
        'outfitInvalidHex',
        'outfitPieceBoyHoodie',
        'outfitPieceBoyPants',
        'outfitPieceGirlHijab',
        'outfitPieceGirlSkirt',
        'outfitPieceGirlTop',
        'outfitResetDefault',
        'outfitResetShort',
        'outfitSliderHue',
        'outfitSliderSaturation',
        'outfitSliderLightness',
        'pairingCodeCopied',
        'pairingCodeHint',
        'pairingCodeLabel',
        'pairingCopyCode',
        'pairingCreateButton',
        'pairingCreateTab',
        'pairingEnterCodeHint',
        'pairingJoinButton',
        'pairingJoinTab',
        'pairingRefreshStatus',
        'pairingRegenerateCode',
        'pairingTitle',
        'pairingWelcomeHint',
        'preset_studying_label',
        'save',
        'settingsAccountSection',
        'settingsAppearance',
        'settingsDeleteAccount',
        'settingsDeleteConfirm',
        'settingsHideActivity',
        'settingsLanguage',
        'settingsNotificationsTitle',
        'settingsProfile',
        'settingsReduceMotion',
        'settingsReduceMotionSubtitle',
        'settingsReplayWelcome',
        'settingsSignOut',
        'settingsTitle',
        'settingsTogetherMode',
        'settingsTogetherModeSubtitle',
        'settingsUnpair',
        'settingsUnpairConfirm',
        'statusMoodTitle',
        'statusMySectionTitle',
        'statusOfflinePending',
        'statusPartnerSectionTitle',
        'statusQuickPresetsTitle',
        'sweetJarAddButton',
        'sweetJarAllCategories',
        'sweetJarCategoryGeneral',
        'sweetJarCategoryMorning',
        'sweetJarCategorySad',
        'sweetJarCategoryStudying',
        'sweetJarDeleteConfirm',
        'sweetJarDrawAgainButton',
        'sweetJarDrawButton',
        'sweetJarEditTitle',
        'sweetJarEmpty',
        'sweetJarEmptyCategory',
        'sweetJarTitle',
        'syncMagicLabel',
        'time_days_ago',
        'time_hours_ago',
        'time_minutes_ago',
        'time_now',
        'time_stale_indicator',
        'welcomeEnvelopeDefaultMessage',
        'welcomeEnvelopeEnterSpace',
        'giftIntroFromTo',
        'giftIntroPage1Title',
        'giftIntroPage1Body',
        'giftIntroPage1Cta',
        'giftIntroPage2Title',
        'giftIntroPage2Line1',
        'giftIntroPage2Line2',
        'giftIntroPage2Line3',
        'giftIntroPage2Cta',
        'giftIntroPage3Title',
        'giftIntroPage3Body',
        'giftIntroPage3Cta',
        'giftIntroSkip',
        'settingsReplayIntro',
        'authNewPasswordTitle',
        'authNewPasswordHint',
        'authNewPasswordConfirmHint',
        'authNewPasswordMismatch',
        'authNewPasswordSaved',
      };

      final baseKeys = arKeys.where((k) => !k.endsWith('_girl')).toSet();
      final girlKeys = arKeys.where((k) => k.endsWith('_girl')).toSet();

      // Invariant A: Every non-_girl key is either paired with _girl or explicitly reviewed neutral.
      final unclassifiedKeys = baseKeys
          .where((k) => !arKeys.contains('${k}_girl') && !kReviewedNeutralArbKeys.contains(k))
          .toList();
      expect(
        unclassifiedKeys,
        isEmpty,
        reason:
            'New ARB keys must either define a `_girl` twin or be explicitly reviewed into kReviewedNeutralArbKeys: $unclassifiedKeys',
      );

      // Invariant B: No stale or overlapping entries in kReviewedNeutralArbKeys.
      final staleNeutral = kReviewedNeutralArbKeys.where((k) => !baseKeys.contains(k)).toList();
      final overlappingNeutral = kReviewedNeutralArbKeys
          .where((k) => arKeys.contains('${k}_girl'))
          .toList();
      expect(staleNeutral, isEmpty, reason: 'Remove deleted keys from kReviewedNeutralArbKeys: $staleNeutral');
      expect(
        overlappingNeutral,
        isEmpty,
        reason: 'Keys with a `_girl` twin must not appear in kReviewedNeutralArbKeys: $overlappingNeutral',
      );

      // Invariant C: All 63 `_girl` keys are actually wired in non-generated `lib/` Dart code.
      expect(girlKeys.length, 64);
      final normalizedL10nDir = '${Platform.pathSeparator}core${Platform.pathSeparator}localization${Platform.pathSeparator}l10n${Platform.pathSeparator}';
      final appDartContents = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart') && !f.path.contains(normalizedL10nDir))
          .map((f) => f.readAsStringSync())
          .join('\n');
      final unwiredGirlKeys = girlKeys.where((k) => !appDartContents.contains(k)).toList();
      expect(
        unwiredGirlKeys,
        isEmpty,
        reason: 'Every `_girl` ARB key must be referenced in `lib/`: $unwiredGirlKeys',
      );
    });
  });
}
