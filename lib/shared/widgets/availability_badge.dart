import 'package:flutter/material.dart';

import '../../core/constants/availability_ids.dart';
import '../../core/theme/colors.dart';

/// Availability badge rendered separately from character art (`CONTRACTS.md` section 7).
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

  Color get _dotColor {
    switch (availability) {
      case AvailabilityId.available:
        return AppColors.calmTeal;
      case AvailabilityId.replyLater:
        return Colors.amberAccent;
      case AvailabilityId.doNotDisturb:
        return const Color(0xFFE07A8D);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final badgeBg = isDark
        ? AppColors.midnightNavy.withValues(alpha: 0.72)
        : AppColors.lightBackground;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: badgeBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _dotColor.withValues(alpha: 0.75),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Container(
              width: compact ? 8 : 10,
              height: compact ? 8 : 10,
              decoration: BoxDecoration(
                color: _dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
