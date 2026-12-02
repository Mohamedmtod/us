import 'package:flutter/material.dart';

import '../../core/constants/activity_ids.dart';
import '../../core/constants/mood_ids.dart';
import '../../core/theme/starry_tokens.dart';
import '../../data/models/status_model.dart';

/// Pure Sync Magic condition evaluator:
/// Triggers when both partners share the same effective activity OR when both
/// share `mood == missing_you`.
class SyncMagicEvaluator {
  SyncMagicEvaluator._();

  static bool isInSync({
    required UserStatus? myStatus,
    required UserStatus? partnerStatus,
    DateTime? now,
  }) {
    if (partnerStatus == null) return false;
    final myActivity = myStatus?.effectiveActivityAt(now) ?? ActivityId.relaxing;
    final partnerActivity = partnerStatus.effectiveActivityAt(now);
    final myMood = myStatus?.moodId ?? MoodId.normal;
    final partnerMood = partnerStatus.moodId;
    return myActivity == partnerActivity ||
        (myMood == MoodId.missingYou && partnerMood == MoodId.missingYou);
  }
}

/// Visual gradient thread (`#2C7B91 -> #9681D9`) connecting both characters
/// during Sync Magic moments.
class SyncMagicConnector extends StatelessWidget {
  const SyncMagicConnector({
    super.key,
    required this.inSync,
    required this.animate,
    this.syncLabel,
    this.horizontal = true,
  });

  final bool inSync;
  final bool animate;
  final String? syncLabel;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final tokens = context.starry;
    final startColor = tokens.syncStart; // #2C7B91
    final endColor = tokens.syncEnd; // #9681D9

    if (!inSync) {
      return ExcludeSemantics(
        child: Icon(
          Icons.favorite_rounded,
          color: tokens.accentOnSurface,
          size: 24,
        ),
      );
    }

    final bar = AnimatedContainer(
      duration: Duration(milliseconds: animate ? 500 : 0),
      width: horizontal ? 44 : 112,
      height: 4,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        gradient: LinearGradient(
          colors: [startColor, endColor],
        ),
        boxShadow: [
          BoxShadow(
            color: endColor.withValues(alpha: 0.45),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            bar,
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.surface,
                border: Border.all(color: endColor, width: 1.5),
              ),
              child: ExcludeSemantics(
                child: Icon(
                  Icons.favorite_rounded,
                  color: endColor,
                  size: 14,
                ),
              ),
            ),
          ],
        ),
        if (syncLabel != null && !horizontal) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              gradient: LinearGradient(
                colors: [
                  startColor.withValues(alpha: 0.25),
                  endColor.withValues(alpha: 0.25),
                ],
              ),
              border: Border.all(color: endColor.withValues(alpha: 0.5)),
            ),
            child: Text(
              syncLabel!,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ],
    );
  }
}
