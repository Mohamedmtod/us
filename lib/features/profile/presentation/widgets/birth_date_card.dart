import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../core/theme/starry_tokens.dart';

/// Optional birth-date row shared by onboarding and Profile.
///
/// Compact single-row layout at normal scale, switching cleanly to stacked
/// label + wrapped actions at >= 1.35x text scale so 375px 1.6x never overflows.
class BirthDateCard extends StatelessWidget {
  const BirthDateCard({
    super.key,
    required this.birthDate,
    required this.onPick,
    required this.onClear,
  });

  final DateTime? birthDate;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.starry;
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final stacked = textScale > 1.35;

    final labelColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.onboardingBirthDateLabel,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        if (birthDate != null)
          Text(
            birthDate!.toIso8601String().split('T').first,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: tokens.textSecondary,
                ),
          ),
      ],
    );

    final actionButtons = Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      children: [
        if (birthDate != null)
          IconButton(
            tooltip: l10n.onboardingBirthDateClear,
            onPressed: onClear,
            icon: const Icon(AppIcons.close, size: 18),
          ),
        TextButton(
          onPressed: onPick,
          child: Text(l10n.onboardingBirthDatePick),
        ),
      ],
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          AppIcons.cake,
                          color: tokens.accentOnSurface,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(child: labelColumn),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  actionButtons,
                ],
              )
            : Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      AppIcons.cake,
                      color: tokens.accentOnSurface,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(child: labelColumn),
                  const SizedBox(width: AppSpacing.s8),
                  actionButtons,
                ],
              ),
      ),
    );
  }
}
