import 'package:flutter/material.dart';

import '../../../../core/constants/activity_ids.dart';
import '../../../../core/constants/availability_ids.dart';
import '../../../../core/constants/mood_ids.dart';
import '../../../../core/constants/quick_presets.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/utils/expiration_helper.dart';

String localizedActivity(AppLocalizations l10n, ActivityId activity) {
  return StatusLabelHelper.activityLabel(
    activity,
    studying: l10n.activity_studying,
    atWork: l10n.activity_at_work,
    working: l10n.activity_working,
    onBreak: l10n.activity_break,
    sleeping: l10n.activity_sleeping,
    relaxing: l10n.activity_relaxing,
  );
}

String localizedMood(AppLocalizations l10n, MoodId mood) {
  return StatusLabelHelper.moodLabel(
    mood,
    normal: l10n.mood_normal,
    happy: l10n.mood_happy,
    calm: l10n.mood_calm,
    sad: l10n.mood_sad,
    upset: l10n.mood_upset,
    missingYou: l10n.mood_missing_you,
  );
}

String localizedAvailability(
  AppLocalizations l10n,
  AvailabilityId availability,
) {
  return StatusLabelHelper.availabilityLabel(
    availability,
    available: l10n.availability_available,
    replyLater: l10n.availability_reply_later,
    doNotDisturb: l10n.availability_do_not_disturb,
  );
}

String localizedPreset(AppLocalizations l10n, QuickPresetId preset) {
  switch (preset) {
    case QuickPresetId.sleeping:
      return '${l10n.preset_sleeping_label} ${preset.emoji}';
    case QuickPresetId.studying:
      return '${l10n.preset_studying_label} ${preset.emoji}';
    case QuickPresetId.atWork:
      return '${l10n.preset_work_label} ${preset.emoji}';
    case QuickPresetId.freeForYou:
      return '${l10n.preset_free_label} ${preset.emoji}';
  }
}

class QuickPresetsBar extends StatelessWidget {
  const QuickPresetsBar({
    super.key,
    required this.onSelectPreset,
    this.activeActivity,
    this.activeMood,
    this.activeAvailability,
  });

  final ValueChanged<QuickPresetId> onSelectPreset;
  final ActivityId? activeActivity;
  final MoodId? activeMood;
  final AvailabilityId? activeAvailability;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.statusQuickPresetsTitle,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: QuickPresetId.values.map((preset) {
              final isActive = activeActivity == preset.activity &&
                  activeMood == preset.mood &&
                  activeAvailability == preset.availability;
              return Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ActionChip(
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  backgroundColor: isActive
                      ? AppColors.primaryLavender.withValues(alpha: 0.35)
                      : (isDark
                          ? AppColors.deepPineTeal.withValues(alpha: 0.85)
                          : scheme.surface),
                  side: BorderSide(
                    color: isActive
                        ? AppColors.primaryLavender
                        : scheme.outline.withValues(alpha: 0.35),
                    width: isActive ? 1.5 : 1,
                  ),
                  label: Text(
                    localizedPreset(l10n, preset),
                    style: TextStyle(color: scheme.onSurface),
                  ),
                  onPressed: () => onSelectPreset(preset),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class DimensionChipSelector<T> extends StatelessWidget {
  const DimensionChipSelector({
    super.key,
    required this.title,
    required this.items,
    required this.selectedItem,
    required this.labelBuilder,
    required this.onSelected,
  });

  final String title;
  final List<T> items;
  final T selectedItem;
  final String Function(T item) labelBuilder;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: items.map((item) {
            final selected = item == selectedItem;
            return ChoiceChip(
              materialTapTargetSize: MaterialTapTargetSize.padded,
              label: Text(
                labelBuilder(item),
                style: TextStyle(
                  color: scheme.onSurface,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              selected: selected,
              selectedColor: AppColors.primaryLavender.withValues(alpha: 0.35),
              backgroundColor: isDark
                  ? AppColors.midnightNavy.withValues(alpha: 0.62)
                  : scheme.surface,
              side: BorderSide(
                color: selected
                    ? AppColors.primaryLavender
                    : scheme.outline.withValues(alpha: 0.3),
                width: selected ? 1.5 : 1,
              ),
              onSelected: (_) => onSelected(item),
            );
          }).toList(),
        ),
      ],
    );
  }
}
