import 'package:flutter/material.dart';

import '../../../core/constants/interaction_types.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';

/// Gentle one-time status banner shown to the sender when their request is
/// accepted or declined (ADR-ENV-15).
class InteractionRequestStatusBanner extends StatelessWidget {
  const InteractionRequestStatusBanner({
    super.key,
    required this.partnerName,
    required this.status,
    this.onDismiss,
  });

  final String partnerName;
  final InteractionRequestStatus status;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final tokens = context.starry;
    final l10n = AppLocalizations.of(context)!;
    final isAccepted = status == InteractionRequestStatus.accepted;
    final message = isAccepted
        ? l10n.interactionAcceptedBanner(partnerName)
        : l10n.interactionDeclinedBanner(partnerName);

    return Card(
      color: tokens.glassSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(color: tokens.glassBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: tokens.textPrimary,
                    ),
              ),
            ),
            if (onDismiss != null)
              IconButton(
                onPressed: onDismiss,
                icon: Icon(
                  Icons.close_rounded,
                  color: tokens.textSecondary,
                  size: 18,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
