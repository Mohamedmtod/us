import 'package:flutter/material.dart';

import '../../../core/constants/activity_ids.dart';
import '../../../core/constants/mood_ids.dart';
import '../../../core/theme/colors.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/character_scene_provider.dart';

/// Manifest-driven CharacterRenderer with deterministic 3-tier fallback
/// (`exact -> activity_normal -> base`) and zero broken images.
class CharacterRenderer extends StatelessWidget {
  const CharacterRenderer({
    super.key,
    required this.avatarType,
    this.activity = ActivityId.relaxing,
    this.mood = MoodId.normal,
    this.size = 140,
    this.availableSceneKeys,
  });

  final AvatarType avatarType;
  final ActivityId activity;
  final MoodId mood;
  final double size;

  /// Optional override for deterministic unit/widget testing.
  final Set<String>? availableSceneKeys;

  @override
  Widget build(BuildContext context) {
    final fallbackAsset = CharacterSceneResolver.baseAsset(avatarType);
    final haloColor = avatarType == AvatarType.boy
        ? AppColors.royalBlue
        : AppColors.primaryLavender;

    if (availableSceneKeys != null) {
      final path = CharacterSceneResolver.resolveAssetFromManifestKeys(
        avatarType: avatarType,
        activity: activity,
        mood: mood,
        manifestKeys: availableSceneKeys!,
      );
      return _CharacterFrame(
        assetPath: path,
        fallbackAsset: fallbackAsset,
        haloColor: haloColor,
        size: size,
      );
    }

    return FutureBuilder<Set<String>>(
      future: CharacterSceneResolver.loadManifestKeys(),
      builder: (context, snapshot) {
        final keys = snapshot.data ?? const <String>{};
        final resolvedPath = keys.isEmpty
            ? fallbackAsset
            : CharacterSceneResolver.resolveAssetFromManifestKeys(
                avatarType: avatarType,
                activity: activity,
                mood: mood,
                manifestKeys: keys,
              );

        return _CharacterFrame(
          assetPath: resolvedPath,
          fallbackAsset: fallbackAsset,
          haloColor: haloColor,
          size: size,
        );
      },
    );
  }
}

/// Combined Together Mode scene renderer (`together_{activity}.png`).
class TogetherCharacterRenderer extends StatelessWidget {
  const TogetherCharacterRenderer({
    super.key,
    required this.activity,
    this.size = 156,
  });

  final ActivityId activity;
  final double size;

  @override
  Widget build(BuildContext context) {
    final path =
        '${CharacterSceneResolver.assetPrefix}together_${activity.id}.png';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.calmTeal.withValues(alpha: 0.25),
            blurRadius: 24,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: AppColors.primaryLavender.withValues(alpha: 0.22),
            blurRadius: 28,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          path,
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => Image.asset(
            CharacterSceneResolver.baseAsset(AvatarType.boy),
            width: size,
            height: size,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

class _CharacterFrame extends StatelessWidget {
  const _CharacterFrame({
    required this.assetPath,
    required this.fallbackAsset,
    required this.haloColor,
    required this.size,
  });

  final String assetPath;
  final String fallbackAsset;
  final Color haloColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: haloColor.withValues(alpha: 0.28),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => Image.asset(
            fallbackAsset,
            width: size,
            height: size,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
