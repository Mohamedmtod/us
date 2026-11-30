import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/activity_ids.dart';
import '../core/constants/mood_ids.dart';
import '../data/models/status_model.dart';
import '../data/models/user_model.dart';

/// Deterministic 3-tier character asset resolver matching `docs/CONTRACTS.md`.
class CharacterSceneResolver {
  CharacterSceneResolver._();

  static const String assetPrefix = 'assets/characters/rendered/';

  static List<String> candidateAssets({
    required AvatarType avatarType,
    required ActivityId activity,
    required MoodId mood,
  }) {
    final avatar = avatarType.id;
    return [
      '$assetPrefix${avatar}_${activity.id}_${mood.id}.png', // Tier 1
      '$assetPrefix${avatar}_${activity.id}_normal.png', // Tier 2
      '$assetPrefix${avatar}_base.png', // Tier 3
    ];
  }

  static String baseAsset(AvatarType avatarType) {
    return '$assetPrefix${avatarType.id}_base.png';
  }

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

/// Day 2 computed scene filename provider (uses lazy expiration locally).
final characterSceneProvider = Provider.family<String, ({AvatarType avatar, UserStatus? status})>(
  (ref, input) {
    final key = CharacterSceneResolver.expectedSceneKey(
      avatarType: input.avatar,
      status: input.status,
    );
    return '${CharacterSceneResolver.assetPrefix}$key.png';
  },
);
