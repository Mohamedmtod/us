import 'package:flutter/material.dart';

import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../core/theme/starry_tokens.dart';

/// Optional birth-date row shared by onboarding and Profile.
///
/// Actions live on their own wrapping line (not a ListTile `trailing`) so long
/// Arabic labels and 1.6x text scale never overflow the card.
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: const ExcludeSemantics(child: Icon(Icons.cake_outlined)),
              title: Text(l10n.onboardingBirthDateLabel),
              subtitle: birthDate != null
                  ? Text(birthDate!.toIso8601String().split('T').first)
                  : null,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [
                  if (birthDate != null)
                    TextButton.icon(
                      onPressed: onClear,
                      icon: const ExcludeSemantics(child: Icon(Icons.close)),
                      label: Text(l10n.onboardingBirthDateClear),
                    ),
                  TextButton(
                    onPressed: onPick,
                    child: Text(l10n.onboardingBirthDatePick),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
