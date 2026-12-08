import 'package:home_widget/home_widget.dart';

import '../../../core/constants/activity_ids.dart';
import '../../../core/constants/availability_ids.dart';
import '../../../core/constants/interaction_types.dart';
import '../../../core/constants/mood_ids.dart';
import '../../../data/models/interaction_model.dart';
import '../../../data/models/status_model.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/character_scene_provider.dart';

/// Pure builder producing the exact 16 frozen keys from `docs/CONTRACTS.md` §6 (ADR-ENV-16).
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
  ];

  static Map<String, String> build({
    required UserProfile? myProfile,
    required UserStatus? myStatus,
    required UserProfile? partnerProfile,
    required UserStatus? partnerStatus,
    required Set<String> manifestKeys,
    CoupleInteraction? pendingIncomingRequest,
    DateTime? now,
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

    final pendingRequestValue = (pendingIncomingRequest != null &&
            pendingIncomingRequest.interactionType.isRequestable)
        ? pendingIncomingRequest.interactionType.id
        : '';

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
