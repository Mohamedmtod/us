import 'package:home_widget/home_widget.dart';

import '../../../core/constants/activity_ids.dart';
import '../../../core/constants/availability_ids.dart';
import '../../../core/constants/interaction_types.dart';
import '../../../core/constants/mood_ids.dart';
import '../../../data/models/interaction_model.dart';
import '../../../data/models/message_model.dart';
import '../../../data/models/status_model.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/character_scene_provider.dart';
import '../../../providers/theme_mode_provider.dart';
import 'widget_settings.dart';
import 'widget_theme_palette.dart';

/// Pure builder producing all 64 keys from `docs/CONTRACTS.md` §6 (ADR-ENV-16/19/20/23/28).
class WidgetPayloadBuilder {
  WidgetPayloadBuilder._();

  static const List<String> contractKeys = [
    'my_name',
    'my_avatar_type',
    'my_activity',
    'my_mood',
    'my_availability',
    'my_scene_key',
    'my_activity_expires_at',
    'partner_name',
    'partner_avatar_type',
    'partner_activity',
    'partner_mood',
    'partner_availability',
    'partner_scene_key',
    'partner_activity_expires_at',
    'last_sync_at',
    'pending_request',
    'latest_note_text',
    'latest_note_sender',
    'latest_note_at',
    'my_outfit_primary',
    'my_outfit_secondary',
    'my_outfit_tertiary',
    'partner_outfit_primary',
    'partner_outfit_secondary',
    'partner_outfit_tertiary',
    'pending_request_id',
    'pending_request_variant',
    'active_moment_type',
    'active_moment_variant',
    'active_moment_status',
    'active_moment_expires_at',
    'active_moment_requester',
    'widget_theme_id',
    'widget_theme_mode',
    'widget_theme_override',
    'widget_show_note',
    'widget_show_availability',
    'widget_show_labels',
    'widget_show_sync',
    'widget_anim_enabled',
    'wt_bg_top',
    'wt_bg_mid',
    'wt_bg_bottom',
    'wt_glass',
    'wt_border',
    'wt_text_primary',
    'wt_text_secondary',
    'wt_accent',
    'wt_on_accent',
    'wt_accent_on_surface',
    'wt_heart',
    'wt_halo_boy',
    'wt_halo_girl',
    'wt_bubble_bg',
    'wt_bubble_me',
    'wt_bubble_partner',
    'wt_pill_bg',
    'wt_avail_available',
    'wt_avail_can_call',
    'wt_avail_reply_later',
    'wt_avail_do_not_disturb',
    'wt_star',
    'wt_glow',
    'wt_is_light',
  ];

  static const Duration defaultMomentTtl = Duration(minutes: 3);

  static Map<String, String> build({
    required UserProfile? myProfile,
    required UserStatus? myStatus,
    required UserProfile? partnerProfile,
    required UserStatus? partnerStatus,
    required Set<String> manifestKeys,
    CoupleInteraction? pendingIncomingRequest,
    CoupleInteraction? activeMoment,
    LittleNote? latestNote,
    DateTime? now,
    Duration momentTtl = defaultMomentTtl,
    AppThemePreset themePreset = AppThemePreset.dark,
    WidgetSettings settings = const WidgetSettings(),
  }) {
    final current = (now ?? DateTime.now()).toUtc();

    final myAvatar = myProfile?.avatarType ?? AvatarType.boy;
    final myEffectiveActivity =
        myStatus?.effectiveActivityAt(current) ?? ActivityId.relaxing;
    final myMood = myStatus?.moodId ?? MoodId.normal;
    final myAvailability = myStatus?.availabilityId ?? AvailabilityId.available;

    final partnerAvatar = partnerProfile?.avatarType ??
        (myAvatar == AvatarType.boy ? AvatarType.girl : AvatarType.boy);
    final partnerEffectiveActivity =
        partnerStatus?.effectiveActivityAt(current) ?? ActivityId.relaxing;
    final partnerMood = partnerStatus?.moodId ?? MoodId.normal;
    final partnerAvailability =
        partnerStatus?.availabilityId ?? AvailabilityId.available;

    final mySceneKey = _resolveSceneKey(
      avatarType: myAvatar,
      activity: myEffectiveActivity,
      mood: myMood,
      manifestKeys: manifestKeys,
    );
    final partnerSceneKey = _resolveSceneKey(
      avatarType: partnerAvatar,
      activity: partnerEffectiveActivity,
      mood: partnerMood,
      manifestKeys: manifestKeys,
    );

    final myExpires = myEffectiveActivity == ActivityId.relaxing
        ? ''
        : (myStatus?.activityExpiresAt?.toUtc().toIso8601String() ?? '');
    final partnerExpires = partnerEffectiveActivity == ActivityId.relaxing
        ? ''
        : (partnerStatus?.activityExpiresAt?.toUtc().toIso8601String() ?? '');

    final latestUpdated = _latestTimestamp(
      myStatus?.updatedAt,
      partnerStatus?.updatedAt,
      fallback: current,
    );

    final hasPendingRequest = pendingIncomingRequest != null &&
        pendingIncomingRequest.interactionType.isRequestable;
    final pendingRequestValue =
        hasPendingRequest ? pendingIncomingRequest.interactionType.id : '';
    final pendingRequestId =
        hasPendingRequest ? pendingIncomingRequest.id : '';
    final pendingRequestVariant =
        hasPendingRequest ? (pendingIncomingRequest.variant?.id ?? '') : '';

    var activeMomentType = '';
    var activeMomentVariant = '';
    var activeMomentStatus = '';
    var activeMomentExpiresAt = '';
    var activeMomentRequester = '';
    if (activeMoment != null) {
      final momentAt =
          (activeMoment.respondedAt ?? activeMoment.createdAt).toUtc();
      final age = current.difference(momentAt);
      if (age >= Duration.zero && age < momentTtl) {
        activeMomentType = activeMoment.interactionType.id;
        activeMomentVariant = activeMoment.variant?.id ?? '';
        activeMomentStatus = activeMoment.status.id;
        activeMomentExpiresAt = momentAt.add(momentTtl).toIso8601String();
        activeMomentRequester =
            activeMoment.senderId == myProfile?.id
                ? myAvatar.id
                : partnerAvatar.id;
      }
    }

    final hasFreshNote = latestNote != null &&
        current.difference(latestNote.createdAt.toUtc()).abs() <
            const Duration(hours: 6);
    final latestNoteText = hasFreshNote ? latestNote.content.trim() : '';
    final latestNoteSender = (!hasFreshNote || myProfile == null)
        ? ''
        : (latestNote.senderId == myProfile.id ? 'me' : 'partner');
    final latestNoteAt =
        hasFreshNote ? latestNote.createdAt.toUtc().toIso8601String() : '';

    return {
      'my_name': myProfile?.displayName ?? '',
      'my_avatar_type': myAvatar.id,
      'my_activity': myEffectiveActivity.id,
      'my_mood': myMood.id,
      'my_availability': myAvailability.id,
      'my_scene_key': mySceneKey,
      'my_activity_expires_at': myExpires,
      'partner_name': partnerProfile?.displayName ?? '',
      'partner_avatar_type': partnerAvatar.id,
      'partner_activity': partnerEffectiveActivity.id,
      'partner_mood': partnerMood.id,
      'partner_availability': partnerAvailability.id,
      'partner_scene_key': partnerSceneKey,
      'partner_activity_expires_at': partnerExpires,
      'last_sync_at': latestUpdated.toUtc().toIso8601String(),
      'pending_request': pendingRequestValue,
      'latest_note_text': latestNoteText,
      'latest_note_sender': latestNoteSender,
      'latest_note_at': latestNoteAt,
      'my_outfit_primary': myProfile?.outfitColorHex ?? '',
      'my_outfit_secondary': myProfile?.outfitSecondaryHex ?? '',
      'my_outfit_tertiary': myProfile?.outfitTertiaryHex ?? '',
      'partner_outfit_primary': partnerProfile?.outfitColorHex ?? '',
      'partner_outfit_secondary': partnerProfile?.outfitSecondaryHex ?? '',
      'partner_outfit_tertiary': partnerProfile?.outfitTertiaryHex ?? '',
      'pending_request_id': pendingRequestId,
      'pending_request_variant': pendingRequestVariant,
      'active_moment_type': activeMomentType,
      'active_moment_variant': activeMomentVariant,
      'active_moment_status': activeMomentStatus,
      'active_moment_expires_at': activeMomentExpiresAt,
      'active_moment_requester': activeMomentRequester,
      ...settings.toPayloadKeys(themePreset),
      ...WidgetThemePalette.forPreset(settings.resolveTheme(themePreset)),
    };
  }

  static String _resolveSceneKey({
    required AvatarType avatarType,
    required ActivityId activity,
    required MoodId mood,
    required Set<String> manifestKeys,
  }) {
    final fullAsset = CharacterSceneResolver.resolveAssetFromManifestKeys(
      avatarType: avatarType,
      activity: activity,
      mood: mood,
      manifestKeys: manifestKeys,
    );
    return fullAsset
        .replaceFirst(CharacterSceneResolver.assetPrefix, '')
        .replaceFirst('.png', '');
  }

  static DateTime _latestTimestamp(
    DateTime? a,
    DateTime? b, {
    required DateTime fallback,
  }) {
    if (a == null && b == null) return fallback;
    if (a == null) return b!;
    if (b == null) return a;
    return a.isAfter(b) ? a : b;
  }
}

abstract class HomeWidgetAdapter {
  Future<void> setAppGroupId(String groupId);
  Future<void> saveWidgetData(String id, String data);
  Future<void> updateWidgets();
  Stream<Uri?> get widgetClicked;
  Future<Uri?> initiallyLaunchedFromApp();
}

class FlutterHomeWidgetAdapter implements HomeWidgetAdapter {
  @override
  Future<void> setAppGroupId(String groupId) =>
      HomeWidget.setAppGroupId(groupId);

  @override
  Future<void> saveWidgetData(String id, String data) =>
      HomeWidget.saveWidgetData<String>(id, data);

  @override
  Future<void> updateWidgets() async {
    await HomeWidget.updateWidget(
      name: 'BetweenUsSmallWidgetProvider',
      qualifiedAndroidName:
          'com.betweenus.between_us.widget.BetweenUsSmallWidgetProvider',
      iOSName: 'BetweenUsWidget',
    );
    await HomeWidget.updateWidget(
      name: 'BetweenUsMediumWidgetProvider',
      qualifiedAndroidName:
          'com.betweenus.between_us.widget.BetweenUsMediumWidgetProvider',
      iOSName: 'BetweenUsWidget',
    );
  }

  @override
  Stream<Uri?> get widgetClicked => HomeWidget.widgetClicked;

  @override
  Future<Uri?> initiallyLaunchedFromApp() =>
      HomeWidget.initiallyLaunchedFromHomeWidget();
}

class HomeWidgetService {
  HomeWidgetService({HomeWidgetAdapter? adapter})
      : _adapter = adapter ?? FlutterHomeWidgetAdapter();

  static const String appGroupId = 'group.com.betweenus.betweenUs';
  final HomeWidgetAdapter _adapter;
  bool _initialized = false;

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await _adapter.setAppGroupId(appGroupId);
    } catch (_) {}
  }

  Future<void> syncPayload(Map<String, String> payload) async {
    await ensureInitialized();
    for (final key in WidgetPayloadBuilder.contractKeys) {
      await _adapter.saveWidgetData(key, payload[key] ?? '');
    }
    await _adapter.updateWidgets();
  }

  Stream<Uri?> get widgetClicked => _adapter.widgetClicked;

  Future<Uri?> initiallyLaunchedFromApp() =>
      _adapter.initiallyLaunchedFromApp();
}
