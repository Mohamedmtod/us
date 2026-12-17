import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/constants/activity_ids.dart';
import '../../../core/constants/mood_ids.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/character_scene_provider.dart';
import '../../../shared/animations/breathing_character.dart';
import '../../../shared/animations/lottie_fx.dart';
import '../../../shared/animations/squish_bounce_wrapper.dart';
import '../data/outfit_recolor_service.dart';

/// Displays [assetPath] with optional masked garment recoloring and falls back
/// smoothly to standard [Image.asset] when default colors are active.
class RecoloredSceneImage extends StatefulWidget {
  const RecoloredSceneImage({
    super.key,
    required this.assetPath,
    required this.fallbackAsset,
    required this.width,
    required this.height,
    this.boyOutfit = const OutfitColorSet(),
    this.girlOutfit = const OutfitColorSet(),
    this.holdBlankWhileRecoloring = false,
    this.errorFallback,
  });

  final String assetPath;
  final String fallbackAsset;
  final double width;
  final double height;
  final OutfitColorSet boyOutfit;
  final OutfitColorSet girlOutfit;
  final bool holdBlankWhileRecoloring;
  final Widget? errorFallback;

  @override
  State<RecoloredSceneImage> createState() => _RecoloredSceneImageState();
}

class _RecoloredSceneImageState extends State<RecoloredSceneImage> {
  ui.Image? _recolored;
  int _loadEpoch = 0;

  @override
  void initState() {
    super.initState();
    if (!(widget.boyOutfit.isDefault && widget.girlOutfit.isDefault)) {
      _recolored = OutfitRecolorService.getCached(
        sceneAssetPath: widget.assetPath,
        boyOutfit: widget.boyOutfit,
        girlOutfit: widget.girlOutfit,
      );
      if (_recolored == null) {
        _syncRecolor();
      }
    }
  }

  @override
  void didUpdateWidget(covariant RecoloredSceneImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath ||
        oldWidget.boyOutfit != widget.boyOutfit ||
        oldWidget.girlOutfit != widget.girlOutfit) {
      _syncRecolor();
    }
  }

  void _syncRecolor() {
    if (widget.boyOutfit.isDefault && widget.girlOutfit.isDefault) {
      if (_recolored != null) {
        setState(() => _recolored = null);
      }
      return;
    }

    final cached = OutfitRecolorService.getCached(
      sceneAssetPath: widget.assetPath,
      boyOutfit: widget.boyOutfit,
      girlOutfit: widget.girlOutfit,
    );
    if (cached != null) {
      if (_recolored != cached) {
        setState(() => _recolored = cached);
      }
      return;
    }

    final epoch = ++_loadEpoch;
    OutfitRecolorService.loadRecolored(
      sceneAssetPath: widget.assetPath,
      boyOutfit: widget.boyOutfit,
      girlOutfit: widget.girlOutfit,
    ).then((img) {
      if (!mounted || epoch != _loadEpoch || img == null) return;
      setState(() => _recolored = img);
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasCustomOutfit =
        !(widget.boyOutfit.isDefault && widget.girlOutfit.isDefault);
    final recolored = _recolored;
    if (recolored != null && hasCustomOutfit) {
      return RawImage(
        image: recolored,
        width: widget.width,
        height: widget.height,
        fit: BoxFit.contain,
      );
    }

    if (hasCustomOutfit && widget.holdBlankWhileRecoloring) {
      return SizedBox(width: widget.width, height: widget.height);
    }

    return Image.asset(
      widget.assetPath,
      width: widget.width,
      height: widget.height,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) =>
          widget.errorFallback ??
          Image.asset(
            widget.fallbackAsset,
            width: widget.width,
            height: widget.height,
            fit: BoxFit.contain,
          ),
    );
  }
}

/// Manifest-driven CharacterRenderer with deterministic 3-tier fallback
/// (`exact -> activity_normal -> base`), smooth scene transitions, and
/// masked garment recoloring.
class CharacterRenderer extends StatelessWidget {
  const CharacterRenderer({
    super.key,
    required this.avatarType,
    this.activity = ActivityId.relaxing,
    this.mood = MoodId.normal,
    this.size = 140,
    this.availableSceneKeys,
    this.animate = false,
    this.outfitColors = const OutfitColorSet(),
    this.onTap,
  });

  final AvatarType avatarType;
  final ActivityId activity;
  final MoodId mood;
  final double size;

  /// Optional override for deterministic unit/widget testing.
  final Set<String>? availableSceneKeys;
  final bool animate;
  final OutfitColorSet outfitColors;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fallbackAsset = CharacterSceneResolver.baseAsset(avatarType);
    final tokens = context.starry;
    final haloColor =
        avatarType == AvatarType.boy ? tokens.haloBoy : tokens.haloGirl;
    final boyOutfit =
        avatarType == AvatarType.boy ? outfitColors : const OutfitColorSet();
    final girlOutfit =
        avatarType == AvatarType.girl ? outfitColors : const OutfitColorSet();

    final syncKeys =
        availableSceneKeys ?? CharacterSceneResolver.cachedManifestKeys;
    if (syncKeys != null && syncKeys.isNotEmpty) {
      final path = CharacterSceneResolver.resolveAssetFromManifestKeys(
        avatarType: avatarType,
        activity: activity,
        mood: mood,
        manifestKeys: syncKeys,
      );
      return _CharacterFrame(
        assetPath: path,
        fallbackAsset: fallbackAsset,
        haloColor: haloColor,
        size: size,
        animate: animate,
        ambientAsset: ambientLottieForStatus(activity, mood),
        boyOutfit: boyOutfit,
        girlOutfit: girlOutfit,
        onTap: onTap,
      );
    }

    return FutureBuilder<Set<String>>(
      initialData: CharacterSceneResolver.cachedManifestKeys,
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
          boyOutfit: boyOutfit,
          girlOutfit: girlOutfit,
          onTap: onTap,
        );
      },
    );
  }
}

/// Combined Together Mode scene renderer (`together_{activity}.png`) supporting
/// simultaneous custom outfit colors for both partners.
class TogetherCharacterRenderer extends StatelessWidget {
  const TogetherCharacterRenderer({
    super.key,
    required this.activity,
    this.explicitAsset,
    this.size = 156,
    this.animate = false,
    this.boyOutfit = const OutfitColorSet(),
    this.girlOutfit = const OutfitColorSet(),
    this.onTap,
  });

  final ActivityId activity;
  final String? explicitAsset;
  final double size;
  final bool animate;
  final OutfitColorSet boyOutfit;
  final OutfitColorSet girlOutfit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final path = explicitAsset ??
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
            gradient: RadialGradient(
              colors: [
                context.starry.secondaryAccent.withValues(alpha: 0.25),
                context.starry.accent.withValues(alpha: 0.14),
                context.starry.accent.withValues(alpha: 0.0),
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: animate ? 380 : 0),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.92, end: 1.0).animate(anim),
                child: child,
              ),
            ),
            child: RecoloredSceneImage(
              key: ValueKey(path),
              assetPath: path,
              fallbackAsset: CharacterSceneResolver.baseAsset(AvatarType.boy),
              width: size,
              height: size,
              boyOutfit: boyOutfit,
              girlOutfit: girlOutfit,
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
    this.boyOutfit = const OutfitColorSet(),
    this.girlOutfit = const OutfitColorSet(),
    this.onTap,
  });

  final String assetPath;
  final String fallbackAsset;
  final Color haloColor;
  final double size;
  final bool animate;
  final String? ambientAsset;
  final OutfitColorSet boyOutfit;
  final OutfitColorSet girlOutfit;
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
                gradient: RadialGradient(
                  colors: [
                    haloColor.withValues(alpha: 0.28),
                    haloColor.withValues(alpha: 0.0),
                  ],
                  stops: const [0.35, 1.0],
                ),
              ),
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: animate ? 380 : 0),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.92, end: 1.0).animate(anim),
                    child: child,
                  ),
                ),
                child: RecoloredSceneImage(
                  key: ValueKey(assetPath),
                  assetPath: assetPath,
                  fallbackAsset: fallbackAsset,
                  width: size,
                  height: size,
                  boyOutfit: boyOutfit,
                  girlOutfit: girlOutfit,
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
                  size: 38,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
