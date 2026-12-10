import 'package:flutter/material.dart';

import '../../../../core/constants/activity_ids.dart';
import '../../../../core/constants/availability_ids.dart';
import '../../../../core/constants/mood_ids.dart';
import '../../../../core/constants/quick_presets.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../core/theme/starry_tokens.dart';
import '../../../../core/utils/expiration_helper.dart';
import '../../../../data/models/user_model.dart';

String localizedActivity(
  AppLocalizations l10n,
  ActivityId activity, {
  AvatarType avatarType = AvatarType.boy,
}) {
  final isGirl = avatarType == AvatarType.girl;
  return StatusLabelHelper.activityLabel(
    activity,
    studying: l10n.activity_studying,
    atWork: isGirl ? l10n.activity_at_work_girl : l10n.activity_at_work,
    working: isGirl ? l10n.activity_working_girl : l10n.activity_working,
    onBreak: l10n.activity_break,
    sleeping: isGirl ? l10n.activity_sleeping_girl : l10n.activity_sleeping,
    relaxing: isGirl ? l10n.activity_relaxing_girl : l10n.activity_relaxing,
  );
}

String localizedMood(
  AppLocalizations l10n,
  MoodId mood, {
  AvatarType avatarType = AvatarType.boy,
}) {
  final isGirl = avatarType == AvatarType.girl;
  return StatusLabelHelper.moodLabel(
    mood,
    normal: l10n.mood_normal,
    happy: isGirl ? l10n.mood_happy_girl : l10n.mood_happy,
    calm: isGirl ? l10n.mood_calm_girl : l10n.mood_calm,
    sad: isGirl ? l10n.mood_sad_girl : l10n.mood_sad,
    upset: isGirl ? l10n.mood_upset_girl : l10n.mood_upset,
    missingYou: isGirl ? l10n.mood_missing_you_girl : l10n.mood_missing_you,
  );
}

String localizedAvailability(
  AppLocalizations l10n,
  AvailabilityId availability, {
  AvatarType avatarType = AvatarType.boy,
}) {
  final isGirl = avatarType == AvatarType.girl;
  return StatusLabelHelper.availabilityLabel(
    availability,
    available: isGirl
        ? l10n.availability_available_girl
        : l10n.availability_available,
    replyLater: l10n.availability_reply_later,
    doNotDisturb: isGirl
        ? l10n.availability_do_not_disturb_girl
        : l10n.availability_do_not_disturb,
  );
}

String localizedPreset(
  AppLocalizations l10n,
  QuickPresetId preset, {
  AvatarType avatarType = AvatarType.boy,
}) {
  final isGirl = avatarType == AvatarType.girl;
  switch (preset) {
    case QuickPresetId.sleeping:
      final label = isGirl
          ? l10n.preset_sleeping_label_girl
          : l10n.preset_sleeping_label;
      return '$label ${preset.emoji}';
    case QuickPresetId.studying:
      return '${l10n.preset_studying_label} ${preset.emoji}';
    case QuickPresetId.atWork:
      final label =
          isGirl ? l10n.preset_work_label_girl : l10n.preset_work_label;
      return '$label ${preset.emoji}';
    case QuickPresetId.freeForYou:
      final label =
          isGirl ? l10n.preset_free_label_girl : l10n.preset_free_label;
      return '$label ${preset.emoji}';
  }
}

class QuickPresetsBar extends StatelessWidget {
  const QuickPresetsBar({
    super.key,
    required this.onSelectPreset,
    this.activeActivity,
    this.activeMood,
    this.activeAvailability,
    this.avatarType = AvatarType.boy,
  });

  final ValueChanged<QuickPresetId> onSelectPreset;
  final ActivityId? activeActivity;
  final MoodId? activeMood;
  final AvailabilityId? activeAvailability;
  final AvatarType avatarType;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.starry;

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
                      ? tokens.accent.withValues(alpha: 0.35)
                      : tokens.glassSurface,
                  side: BorderSide(
                    color: isActive ? tokens.accent : tokens.controlBorder,
                    width: isActive ? 2 : 1,
                  ),
                  label: Text(
                    localizedPreset(l10n, preset, avatarType: avatarType),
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
    final tokens = context.starry;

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
              selectedColor: tokens.accent.withValues(alpha: 0.35),
              backgroundColor: tokens.glassSurface,
              side: BorderSide(
                color: selected ? tokens.accent : tokens.controlBorder,
                width: selected ? 2 : 1,
              ),
              onSelected: (_) => onSelected(item),
            );
          }).toList(),
        ),
      ],
    );
  }
}
