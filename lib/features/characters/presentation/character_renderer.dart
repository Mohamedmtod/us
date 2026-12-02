import 'package:flutter/material.dart';

import '../../../core/constants/activity_ids.dart';
import '../../../core/constants/mood_ids.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/character_scene_provider.dart';
import '../../../shared/animations/breathing_character.dart';
import '../../../shared/animations/lottie_fx.dart';
import '../../../shared/animations/squish_bounce_wrapper.dart';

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
    this.animate = false,
    this.onTap,
  });

  final AvatarType avatarType;
  final ActivityId activity;
  final MoodId mood;
  final double size;

  /// Optional override for deterministic unit/widget testing.
  final Set<String>? availableSceneKeys;
  final bool animate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fallbackAsset = CharacterSceneResolver.baseAsset(avatarType);
    final tokens = context.starry;
    final haloColor =
        avatarType == AvatarType.boy ? tokens.haloBoy : tokens.haloGirl;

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
        animate: animate,
        ambientAsset: ambientLottieForStatus(activity, mood),
        onTap: onTap,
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
          animate: animate,
          ambientAsset: ambientLottieForStatus(activity, mood),
          onTap: onTap,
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
    this.animate = false,
    this.onTap,
  });

  final ActivityId activity;
  final double size;
  final bool animate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final path =
        '${CharacterSceneResolver.assetPrefix}together_${activity.id}.png';
    return SquishBounceWrapper(
      animate: animate,
      onTap: onTap,
      child: BreathingCharacter(
        animate: animate,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: context.starry.secondaryAccent.withValues(alpha: 0.25),
                blurRadius: 24,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: context.starry.accent.withValues(alpha: 0.22),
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
    required this.animate,
    this.ambientAsset,
    this.onTap,
  });

  final String assetPath;
  final String fallbackAsset;
  final Color haloColor;
  final double size;
  final bool animate;
  final String? ambientAsset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SquishBounceWrapper(
      animate: animate,
      onTap: onTap,
      child: BreathingCharacter(
        animate: animate,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topRight,
          children: [
            Container(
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
            ),
            if (ambientAsset != null && animate)
              Positioned(
                top: -4,
                right: -4,
                child: LottieFx(
                  assetPath: ambientAsset!,
                  animate: animate,
                  size: 30,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
