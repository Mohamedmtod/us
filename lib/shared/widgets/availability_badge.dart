import 'package:flutter/material.dart';

import '../../core/constants/availability_ids.dart';
import '../../core/theme/starry_tokens.dart';

/// Availability badge rendered separately from character art (`CONTRACTS.md` section 7).
/// The status is never conveyed by color alone: the label is always shown.
class AvailabilityBadge extends StatelessWidget {
  const AvailabilityBadge({
    super.key,
    required this.availability,
    required this.label,
    this.compact = false,
  });

  final AvailabilityId availability;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.starry;
    final dotColor = switch (availability) {
      AvailabilityId.available => tokens.available,
      AvailabilityId.canCall => tokens.canCall,
      AvailabilityId.replyLater => tokens.replyLater,
      AvailabilityId.doNotDisturb => tokens.doNotDisturb,
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.s8 : AppSpacing.s12,
        vertical: AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: tokens.pillSurface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: dotColor.withValues(alpha: 0.75)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Container(
              width: compact ? 8 : 12,
              height: compact ? 8 : 12,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
