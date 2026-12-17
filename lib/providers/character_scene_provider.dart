import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/activity_ids.dart';
import '../core/constants/interaction_types.dart';
import '../core/constants/mood_ids.dart';
import '../data/models/status_model.dart';
import '../data/models/user_model.dart';

/// Deterministic 3-tier character asset resolver backed by `assets/characters/manifest.json`.
class CharacterSceneResolver {
  CharacterSceneResolver._();

  static const String manifestPath = 'assets/characters/manifest.json';
  static const String assetPrefix = 'assets/characters/rendered/';

  static Future<Set<String>>? _cachedManifestKeys;
  static Set<String>? _loadedManifestKeys;

  static Set<String>? get cachedManifestKeys => _loadedManifestKeys;

  static Future<Set<String>> loadManifestKeys({AssetBundle? bundle}) {
    if (bundle != null) {
      return _readManifestKeys(bundle);
    }
    return _cachedManifestKeys ??= _readManifestKeys(rootBundle, cacheSync: true);
  }

  static Future<Set<String>> _readManifestKeys(
    AssetBundle bundle, {
    bool cacheSync = false,
  }) async {
    try {
      final raw = await bundle.loadString(manifestPath);
      final jsonMap = jsonDecode(raw) as Map<String, dynamic>;
      final scenes = jsonMap['scenes'] as List<dynamic>? ?? const [];
      final keys = scenes
          .map((item) => (item as Map<String, dynamic>)['key'] as String?)
          .whereType<String>()
          .toSet();
      if (cacheSync && keys.isNotEmpty) {
        _loadedManifestKeys = keys;
      }
      return keys;
    } catch (_) {
      return const <String>{};
    }
  }

  static String _tier2FallbackMood(ActivityId activity, MoodId mood) {
    switch (activity) {
      case ActivityId.sleeping:
        return MoodId.calm.id;
      case ActivityId.onBreak:
        return mood == MoodId.upset ? MoodId.sad.id : MoodId.happy.id;
      case ActivityId.relaxing:
        return MoodId.happy.id;
      case ActivityId.studying:
      case ActivityId.atWork:
      case ActivityId.working:
      case ActivityId.coding:
      case ActivityId.homework:
        return MoodId.normal.id;
    }
  }

  static List<String> candidateKeys({
    required AvatarType avatarType,
    required ActivityId activity,
    required MoodId mood,
  }) {
    final avatar = avatarType.id;
    final tier1 = '${avatar}_${activity.id}_${mood.id}';
    final tier2Smart =
        '${avatar}_${activity.id}_${_tier2FallbackMood(activity, mood)}';
    final tier2Legacy = '${avatar}_${activity.id}_normal';
    final tier3 = '${avatar}_base';
    return <String>[
      tier1,
      if (tier2Smart != tier1) tier2Smart,
      if (tier2Legacy != tier1 && tier2Legacy != tier2Smart) tier2Legacy,
      if (activity == ActivityId.coding) '${avatar}_working_normal',
      if (activity == ActivityId.homework || activity == ActivityId.coding)
        '${avatar}_studying_normal',
      tier3,
    ];
  }

  static List<String> candidateAssets({
    required AvatarType avatarType,
    required ActivityId activity,
    required MoodId mood,
  }) {
    return candidateKeys(
      avatarType: avatarType,
      activity: activity,
      mood: mood,
    ).map((k) => '$assetPrefix$k.png').toList();
  }

  /// Maps an interaction moment (`type`, `variant`, `isReject`) to its
  /// gesture identifier (`kiss_cheek`, `kiss_head`, `hug`, `sad`), or `null`
  /// if the interaction has no gesture scene.
  /// Maps an interaction moment (`type`, `variant`, `isReject`, `requesterAvatar`)
  /// to its gesture identifier (`kiss_cheek`, `kiss_cheek_girl`, `kiss_head`,
  /// `kiss_head_girl`, `hug`, `im_here`, `sad`), or `null` if none.
  ///
  /// Rule ("اللي بيطلب هو اللي بيتباس"): when [AvatarType.boy] requests a kiss,
  /// the girl kisses the boy (`*_girl`); otherwise the boy kisses the girl.
  static String? gestureNameForMoment({
    required InteractionType type,
    KissVariant? variant,
    required bool isReject,
    AvatarType? requesterAvatar,
  }) {
    if (isReject) return 'sad';
    if (type == InteractionType.hug) return 'hug';
    if (type == InteractionType.imHere) return 'im_here';
    if (type == InteractionType.kiss) {
      final base = variant == KissVariant.head ? 'kiss_head' : 'kiss_cheek';
      return requesterAvatar == AvatarType.boy ? '${base}_girl' : base;
    }
    return null;
  }

  /// Synchronously resolves an optional gesture moment scene from loaded
  /// [manifestKeys], or returns `null` for programmatic fallback.
  static String? resolveGestureAssetFromManifestKeys({
    required String gesture,
    required Set<String> manifestKeys,
  }) {
    final key = 'together_$gesture';
    if (manifestKeys.contains(key)) {
      return '$assetPrefix$key.png';
    }
    return null;
  }

  /// Resolves an optional gesture moment scene (`kiss_cheek`, `kiss_head`,
  /// `hug`, `sad`) from `manifest.json`, or returns `null` to trigger the
  /// programmatic `InteractionMomentStage` fallback.
  static Future<String?> resolveGestureAsset(
    String gesture, {
    AssetBundle? bundle,
  }) async {
    final keys = await loadManifestKeys(bundle: bundle);
    return resolveGestureAssetFromManifestKeys(
      gesture: gesture,
      manifestKeys: keys,
    );
  }

  static String baseAsset(AvatarType avatarType) {
    return '$assetPrefix${avatarType.id}_base.png';
  }

  /// Resolves Tier 1 -> Tier 2 -> Tier 3 from manifest scene keys.
  static String resolveAssetFromManifestKeys({
    required AvatarType avatarType,
    required ActivityId activity,
    required MoodId mood,
    required Set<String> manifestKeys,
  }) {
    final keys = candidateKeys(
      avatarType: avatarType,
      activity: activity,
      mood: mood,
    );
    for (final key in keys) {
      if (manifestKeys.contains(key)) {
        return '$assetPrefix$key.png';
      }
    }
    return baseAsset(avatarType);
  }

  /// Resolves Tier 1 -> Tier 2 -> Tier 3 from asset bundle paths (`assets/characters/rendered/*.png`).
  static String resolveFromAvailableAssets({
    required AvatarType avatarType,
    required ActivityId activity,
    required MoodId mood,
    required Set<String> availableAssets,
  }) {
    final candidates = candidateAssets(
      avatarType: avatarType,
      activity: activity,
      mood: mood,
    );
    for (final candidate in candidates) {
      if (availableAssets.contains(candidate)) {
        return candidate;
      }
    }
    return candidates.last;
  }

  /// Returns `assets/characters/rendered/together_{activity}.png` when both
  /// partners share a supported Together Mode activity in `manifest.json`.
  static String? resolveTogetherAsset({
    required ActivityId myActivity,
    required ActivityId partnerActivity,
    required Set<String> manifestKeys,
  }) {
    if (myActivity != partnerActivity) return null;
    final key = 'together_${myActivity.id}';
    if (manifestKeys.contains(key)) {
      return '$assetPrefix$key.png';
    }
    return null;
  }

  static String expectedSceneKey({
    required AvatarType avatarType,
    required UserStatus? status,
    DateTime? now,
  }) {
    final activity = status?.effectiveActivityAt(now) ?? ActivityId.relaxing;
    final mood = status?.moodId ?? MoodId.normal;
    return '${avatarType.id}_${activity.id}_${mood.id}';
  }
}

final characterManifestKeysProvider = FutureProvider<Set<String>>(
  (ref) => CharacterSceneResolver.loadManifestKeys(),
);

/// Day 3 manifest-aware scene path provider (3-tier fallback + lazy expiration).
final characterSceneProvider =
    Provider.family<String, ({AvatarType avatar, UserStatus? status})>(
  (ref, input) {
    final keys =
        ref.watch(characterManifestKeysProvider).valueOrNull ?? const <String>{};
    final activity = input.status?.effectiveActivityAt() ?? ActivityId.relaxing;
    final mood = input.status?.moodId ?? MoodId.normal;
    if (keys.isEmpty) {
      return CharacterSceneResolver.baseAsset(input.avatar);
    }
    return CharacterSceneResolver.resolveAssetFromManifestKeys(
      avatarType: input.avatar,
      activity: activity,
      mood: mood,
      manifestKeys: keys,
    );
  },
);

class TogetherModeNotifier extends StateNotifier<bool> {
  TogetherModeNotifier() : super(true) {
    _load();
  }

  static const String _prefKey = 'between_us_together_mode_enabled';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getBool(_prefKey);
      if (saved != null && mounted) {
        state = saved;
      }
    } catch (_) {}
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, value);
    } catch (_) {}
  }
}

/// Supporting provider (`CONTRACTS.md` section 5 / ADR-ENV-13):
/// Auto-displays Together Mode when true and asset exists; falls back side-by-side otherwise.
final togetherModeEnabledProvider =
    StateNotifierProvider<TogetherModeNotifier, bool>(
  (ref) => TogetherModeNotifier(),
);
