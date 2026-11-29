import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/activity_ids.dart';
import '../../../core/constants/mood_ids.dart';
import '../../../core/theme/colors.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/character_scene_provider.dart';

/// Day 1 CharacterRenderer skeleton with 3-tier fallback (`exact -> activity_normal -> base`).
/// Day 3 will expand this with `tool/sync_character_assets.dart` and `manifest.json`.
class CharacterRenderer extends StatefulWidget {
  const CharacterRenderer({
    super.key,
    required this.avatarType,
    this.activity = ActivityId.relaxing,
    this.mood = MoodId.normal,
    this.size = 140,
  });

  final AvatarType avatarType;
  final ActivityId activity;
  final MoodId mood;
  final double size;

  @override
  State<CharacterRenderer> createState() => _CharacterRendererState();
}

class _CharacterRendererState extends State<CharacterRenderer> {
  static Future<Set<String>>? _cachedAssetKeys;

  static Future<Set<String>> _loadAssetKeys() {
    return _cachedAssetKeys ??= AssetManifest.loadFromAssetBundle(rootBundle)
        .then((manifest) => manifest.listAssets().toSet())
        .catchError((_) => <String>{});
  }

  @override
  Widget build(BuildContext context) {
    final fallbackAsset = CharacterSceneResolver.baseAsset(widget.avatarType);
    final haloColor = widget.avatarType == AvatarType.boy
        ? AppColors.royalBlue
        : AppColors.primaryLavender;

    return FutureBuilder<Set<String>>(
      future: _loadAssetKeys(),
      builder: (context, snapshot) {
        final available = snapshot.data ?? const <String>{};
        final resolvedPath = available.isEmpty
            ? fallbackAsset
            : CharacterSceneResolver.resolveFromAvailableAssets(
                avatarType: widget.avatarType,
                activity: widget.activity,
                mood: widget.mood,
                availableAssets: available,
              );

        return Container(
          width: widget.size,
          height: widget.size,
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
              resolvedPath,
              width: widget.size,
              height: widget.size,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Image.asset(
                fallbackAsset,
                width: widget.size,
                height: widget.size,
                fit: BoxFit.contain,
              ),
            ),
          ),
        );
      },
    );
  }
}
