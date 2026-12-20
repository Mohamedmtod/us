import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';

import '../../core/theme/starry_tokens.dart';

/// Accessible semantic alert banner for inline form/network feedback.
class InlineErrorBanner extends StatelessWidget {
  const InlineErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final tokens = context.starry;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: tokens.errorSurface,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(color: tokens.errorBorder),
        ),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Icon(
                AppIcons.info,
                size: 20,
                color: tokens.errorText,
              ),
            ),
            const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.errorText,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
