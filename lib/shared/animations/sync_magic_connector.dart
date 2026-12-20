import 'package:between_us/core/theme/app_icons.dart';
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

/// Visual gradient thread (`#2C7B91 -> #9681D9`) and gentle heartbeat
/// connecting both characters in the Hero Card.
class SyncMagicConnector extends StatefulWidget {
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
  State<SyncMagicConnector> createState() => _SyncMagicConnectorState();
}

class _SyncMagicConnectorState extends State<SyncMagicConnector>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );
    _syncPlayback();
  }

  @override
  void didUpdateWidget(covariant SyncMagicConnector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncPlayback();
    }
  }

  void _syncPlayback() {
    if (widget.animate) {
      if (!_pulse.isAnimating) {
        _pulse.repeat(reverse: true);
      }
    } else {
      if (_pulse.isAnimating) {
        _pulse.stop();
      }
      if (_pulse.value != 0.0) {
        _pulse.value = 0.0;
      }
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.starry;
    final startColor = tokens.syncStart; // #2C7B91
    final endColor = tokens.syncEnd; // #9681D9

    if (!widget.inSync) {
      return RepaintBoundary(
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) {
            final t = widget.animate
                ? Curves.easeInOut.transform(_pulse.value)
                : 0.0;
            final scale = 1.0 + 0.14 * t;
            return Transform.scale(scale: scale, child: child);
          },
          child: ExcludeSemantics(
            child: Icon(
              AppIcons.heartFill,
              color: tokens.accentOnSurface,
              size: 24,
            ),
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final t = widget.animate
                  ? Curves.easeInOut.transform(_pulse.value)
                  : 0.5;
              final heartScale = 1.0 + 0.18 * t;
              final glowAlpha = 0.25 + 0.35 * t;
              final bar = AnimatedContainer(
                duration: Duration(milliseconds: widget.animate ? 500 : 0),
                width: widget.horizontal ? 44 : 112,
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  gradient: LinearGradient(
                    colors: [startColor, endColor],
                    begin: Alignment(-1.0 + t * 0.6, 0),
                    end: Alignment(1.0 - t * 0.6, 0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: endColor.withValues(alpha: glowAlpha),
                      blurRadius: 10 + 4 * t,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              );

              return Stack(
                alignment: Alignment.center,
                children: [
                  bar,
                  Transform.scale(
                    scale: heartScale,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Theme.of(context).colorScheme.surface,
                        border: Border.all(color: endColor, width: 1.5),
                      ),
                      child: ExcludeSemantics(
                        child: Icon(
                          AppIcons.heartFill,
                          color: endColor,
                          size: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          if (widget.syncLabel != null && !widget.horizontal) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                widget.syncLabel!,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: tokens.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
