import 'package:between_us/core/theme/app_icons.dart';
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
    coding: isGirl ? l10n.activity_coding_girl : l10n.activity_coding,
    homework: isGirl ? l10n.activity_homework_girl : l10n.activity_homework,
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
    canCall: isGirl
        ? l10n.availability_can_call_girl
        : l10n.availability_can_call,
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
      return isGirl
          ? l10n.preset_sleeping_label_girl
          : l10n.preset_sleeping_label;
    case QuickPresetId.studying:
      return l10n.preset_studying_label;
    case QuickPresetId.atWork:
      return isGirl ? l10n.preset_work_label_girl : l10n.preset_work_label;
    case QuickPresetId.freeForYou:
      return isGirl ? l10n.preset_free_label_girl : l10n.preset_free_label;
  }
}

IconData _presetIcon(QuickPresetId preset, AvatarType avatarType) {
  switch (preset) {
    case QuickPresetId.sleeping:
      return AppIcons.bedtime;
    case QuickPresetId.studying:
      return AppIcons.book;
    case QuickPresetId.atWork:
      return avatarType == AvatarType.girl
          ? AppIcons.school
          : AppIcons.storefront;
    case QuickPresetId.freeForYou:
      return AppIcons.heart;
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
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: QuickPresetId.values.map((preset) {
            final isActive = activeActivity == preset.activity &&
                activeMood == preset.mood &&
                activeAvailability == preset.availability;
            return ActionChip(
              materialTapTargetSize: MaterialTapTargetSize.padded,
              avatar: Icon(
                _presetIcon(preset, avatarType),
                size: 18,
                color: isActive ? tokens.accentOnSurface : scheme.onSurfaceVariant,
              ),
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
            );
          }).toList(),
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

/// Balanced 2x2 availability grid (`available`, `can_call`, `reply_later`, `do_not_disturb`).
class AvailabilityGridSelector extends StatelessWidget {
  const AvailabilityGridSelector({
    super.key,
    required this.title,
    required this.selectedItem,
    required this.labelBuilder,
    required this.onSelected,
  });

  final String title;
  final AvailabilityId selectedItem;
  final String Function(AvailabilityId item) labelBuilder;
  final ValueChanged<AvailabilityId> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.starry;
    final items = AvailabilityId.values;
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final useWrap = textScale > 1.35;

    Widget buildChip(AvailabilityId item) {
      final selected = item == selectedItem;
      final dotColor = tokens.availabilityColor(item.id);
      return ChoiceChip(
        materialTapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        labelPadding: EdgeInsets.zero,
        showCheckmark: false,
        avatar: item == AvailabilityId.canCall
            ? Icon(AppIcons.call, size: 16, color: dotColor)
            : Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            labelBuilder(item),
            maxLines: 1,
            style: TextStyle(
              color: scheme.onSurface,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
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
    }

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
        if (useWrap)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items.map(buildChip).toList(),
          )
        else
          Column(
            children: [
              Row(
                children: [
                  Expanded(child: buildChip(items[0])),
                  const SizedBox(width: 8),
                  Expanded(child: buildChip(items[1])),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: buildChip(items[2])),
                  const SizedBox(width: 8),
                  Expanded(child: buildChip(items[3])),
                ],
              ),
            ],
          ),
      ],
    );
  }
}
