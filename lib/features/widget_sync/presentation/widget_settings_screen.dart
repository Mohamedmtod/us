import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/activity_ids.dart';
import '../../../core/constants/availability_ids.dart';
import '../../../core/constants/mood_ids.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../core/theme/theme.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../providers/theme_mode_provider.dart';
import '../../../providers/widget_payload_provider.dart';
import '../../../providers/widget_settings_provider.dart';
import '../../../shared/widgets/starry_app_bar.dart';
import '../../../shared/widgets/starry_backdrop.dart';
import '../../characters/presentation/character_renderer.dart';
import '../../home/presentation/widgets/status_selectors.dart';
import '../data/widget_pin_service.dart';
import '../data/widget_settings.dart';

/// Dedicated customization screen for the Android home-screen widget (ADR-ENV-28).
class WidgetSettingsScreen extends ConsumerStatefulWidget {
  const WidgetSettingsScreen({super.key});

  @override
  ConsumerState<WidgetSettingsScreen> createState() =>
      _WidgetSettingsScreenState();
}

class _WidgetSettingsScreenState extends ConsumerState<WidgetSettingsScreen> {
  bool _previewMedium = true;
  bool _pinning = false;

  String _presetTitle(AppLocalizations l10n, AppThemePreset preset) {
    switch (preset) {
      case AppThemePreset.dark:
        return l10n.appearanceDark;
      case AppThemePreset.modernTwilight:
        return l10n.appearanceModernTwilight;
      case AppThemePreset.royalNavy:
        return l10n.appearanceRoyalNavy;
      case AppThemePreset.oceanNight:
        return l10n.appearanceOceanNight;
      case AppThemePreset.velvetRose:
        return l10n.appearanceVelvetRose;
      case AppThemePreset.mochaNight:
        return l10n.appearanceMochaNight;
      case AppThemePreset.azureBreeze:
        return l10n.appearanceAzureBreeze;
      case AppThemePreset.light:
        return l10n.appearanceLight;
      case AppThemePreset.warmIvory:
        return l10n.appearanceWarmIvory;
      case AppThemePreset.sageMorning:
        return l10n.appearanceSageMorning;
      case AppThemePreset.peachGlow:
        return l10n.appearancePeachGlow;
    }
  }

  Future<void> _showWidgetThemeSheet(
    BuildContext context,
    WidgetSettings settings,
    AppThemePreset effectivePreset,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.starry;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final useSingleColumn = MediaQuery.textScalerOf(ctx).scale(1) > 1.3 ||
            MediaQuery.sizeOf(ctx).width < 340;
        final presets = AppThemePreset.values;
        final darkPresets = presets.where((p) => !p.isLight).toList();
        final lightPresets = presets.where((p) => p.isLight).toList();
        final maxHeight = MediaQuery.sizeOf(ctx).height * 0.82;

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s8,
                AppSpacing.s16,
                AppSpacing.s24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.widgetCustomThemeLabel,
                    textAlign: TextAlign.center,
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  _buildSectionHeader(
                    ctx,
                    icon: AppIcons.moonFill,
                    label: l10n.appearanceSectionDark,
                    tokens: tokens,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  _buildPresetList(
                    ctx,
                    l10n,
                    tokens,
                    presets: darkPresets,
                    selected: effectivePreset,
                    useSingleColumn: useSingleColumn,
                    onSelect: (preset) {
                      ref.read(widgetSettingsProvider.notifier).update(
                            settings.copyWith(
                              followAppTheme: false,
                              customTheme: preset,
                            ),
                          );
                      Navigator.of(ctx).pop();
                    },
                  ),
                  const SizedBox(height: AppSpacing.s24),
                  _buildSectionHeader(
                    ctx,
                    icon: AppIcons.sunFill,
                    label: l10n.appearanceSectionLight,
                    tokens: tokens,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  _buildPresetList(
                    ctx,
                    l10n,
                    tokens,
                    presets: lightPresets,
                    selected: effectivePreset,
                    useSingleColumn: useSingleColumn,
                    onSelect: (preset) {
                      ref.read(widgetSettingsProvider.notifier).update(
                            settings.copyWith(
                              followAppTheme: false,
                              customTheme: preset,
                            ),
                          );
                      Navigator.of(ctx).pop();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(
    BuildContext ctx, {
    required IconData icon,
    required String label,
    required StarryTokens tokens,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: tokens.accentOnSurface),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Text(
            label,
            style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: tokens.textPrimary,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildPresetList(
    BuildContext ctx,
    AppLocalizations l10n,
    StarryTokens tokens, {
    required List<AppThemePreset> presets,
    required AppThemePreset selected,
    required bool useSingleColumn,
    required ValueChanged<AppThemePreset> onSelect,
  }) {
    if (useSingleColumn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final preset in presets) ...[
            _buildSwatchCard(ctx, l10n, tokens, preset, preset == selected, onSelect),
            if (preset != presets.last) const SizedBox(height: AppSpacing.s12),
          ],
        ],
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: presets.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.s12,
        mainAxisSpacing: AppSpacing.s12,
        mainAxisExtent: 96,
      ),
      itemBuilder: (ctx, i) => _buildSwatchCard(
        ctx,
        l10n,
        tokens,
        presets[i],
        presets[i] == selected,
        onSelect,
      ),
    );
  }

  Widget _buildSwatchCard(
    BuildContext ctx,
    AppLocalizations l10n,
    StarryTokens tokens,
    AppThemePreset preset,
    bool isSelected,
    ValueChanged<AppThemePreset> onSelect,
  ) {
    final swatch = AppTheme.tokensForPreset(preset);
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.control),
      onTap: () => onSelect(preset),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.glassSurface,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(
            color: isSelected ? tokens.accent : tokens.glassBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 24,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [swatch.backdropTop, swatch.backdropBottom],
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: swatch.glassBorder),
                      ),
                      alignment: AlignmentDirectional.centerStart,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s8,
                      ),
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: swatch.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: AppSpacing.s8),
                    Icon(
                      AppIcons.checkCircle,
                      size: 18,
                      color: tokens.accentOnSurface,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                _presetTitle(l10n, preset),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: tokens.textPrimary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handlePin() async {
    if (_pinning) return;
    setState(() => _pinning = true);
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final service = ref.read(widgetPinServiceProvider);
      final ok = await service.pinWidget(isMedium: _previewMedium);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            ok ? l10n.widgetPinRequested : l10n.widgetPinUnsupported,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _pinning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.starry;
    final settings = ref.watch(widgetSettingsProvider);
    final appPreset = ref.watch(themePresetProvider);
    final effectivePreset = settings.resolveTheme(appPreset);
    final previewTokens = AppTheme.tokensForPreset(effectivePreset);
    final myProfile = ref.watch(currentProfileProvider).valueOrNull;
    final partnerProfile = ref.watch(partnerProfileProvider).valueOrNull;
    final notifier = ref.read(widgetSettingsProvider.notifier);

    // Keep payload provider live so changes sync immediately to the launcher widget.
    ref.watch(widgetPayloadProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: StarryAppBar(title: l10n.widgetSettingsTitle),
      body: StarryBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.s16),
            children: [
              // Size toggle for design preview & pin button
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: Center(child: Text(l10n.widgetSizeMedium)),
                      selected: _previewMedium,
                      onSelected: (_) => setState(() => _previewMedium = true),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: ChoiceChip(
                      label: Center(child: Text(l10n.widgetSizeSmall)),
                      selected: !_previewMedium,
                      onSelected: (_) => setState(() => _previewMedium = false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s12),
              _WidgetLivePreviewCard(
                tokens: previewTokens,
                isLight: effectivePreset.isLight,
                isMedium: _previewMedium,
                settings: settings,
                myName: myProfile?.displayName ?? 'Mohamed',
                partnerName: partnerProfile?.displayName ?? 'Tasbeeh',
                myAvatar: myProfile?.avatarType ?? AvatarType.boy,
                partnerAvatar: partnerProfile?.avatarType ?? AvatarType.girl,
              ),
              const SizedBox(height: AppSpacing.s8),
              Text(
                l10n.widgetPreviewDisclaimer,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: tokens.textSecondary,
                    ),
              ),
              const SizedBox(height: AppSpacing.s16),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const ExcludeSemantics(
                        child: Icon(AppIcons.brightness),
                      ),
                      title: Text(l10n.widgetFollowAppTheme),
                      subtitle: Text(l10n.widgetFollowAppThemeSubtitle),
                      value: settings.followAppTheme,
                      onChanged: (val) => notifier.update(
                        settings.copyWith(
                          followAppTheme: val,
                          customTheme:
                              val ? settings.customTheme : effectivePreset,
                        ),
                      ),
                    ),
                    if (!settings.followAppTheme) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const ExcludeSemantics(
                          child: Icon(AppIcons.widget),
                        ),
                        title: Text(l10n.widgetCustomThemeLabel),
                        subtitle: Text(_presetTitle(l10n, effectivePreset)),
                        trailing: const ExcludeSemantics(
                          child: Icon(AppIcons.chevron),
                        ),
                        onTap: () => _showWidgetThemeSheet(
                          context,
                          settings,
                          effectivePreset,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                child: Text(
                  l10n.widgetContentSection,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: tokens.textPrimary,
                      ),
                ),
              ),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text(l10n.widgetShowNote),
                      value: settings.showNoteBubble,
                      onChanged: (val) =>
                          notifier.update(settings.copyWith(showNoteBubble: val)),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: Text(l10n.widgetShowAvailability),
                      value: settings.showAvailability,
                      onChanged: (val) => notifier
                          .update(settings.copyWith(showAvailability: val)),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: Text(l10n.widgetShowLabels),
                      value: settings.showLabels,
                      onChanged: (val) =>
                          notifier.update(settings.copyWith(showLabels: val)),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: Text(l10n.widgetShowSync),
                      value: settings.showSyncTime,
                      onChanged: (val) =>
                          notifier.update(settings.copyWith(showSyncTime: val)),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: Text(l10n.widgetAnimEnabled),
                      subtitle: Text(l10n.widgetAnimEnabledSubtitle),
                      value: settings.animEnabled,
                      onChanged: (val) =>
                          notifier.update(settings.copyWith(animEnabled: val)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              FilledButton.icon(
                onPressed: _pinning ? null : _handlePin,
                icon: const Icon(AppIcons.pin, size: 18),
                label: Text(l10n.widgetPinButton),
              ),
              const SizedBox(height: AppSpacing.s16),
            ],
          ),
        ),
      ),
    );
  }
}

class _WidgetLivePreviewCard extends StatelessWidget {
  const _WidgetLivePreviewCard({
    required this.tokens,
    required this.isLight,
    required this.isMedium,
    required this.settings,
    required this.myName,
    required this.partnerName,
    required this.myAvatar,
    required this.partnerAvatar,
  });

  final StarryTokens tokens;
  final bool isLight;
  final bool isMedium;
  final WidgetSettings settings;
  final String myName;
  final String partnerName;
  final AvatarType myAvatar;
  final AvatarType partnerAvatar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cardWidth = isMedium ? double.infinity : 196.0;

    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: cardWidth,
        padding: const EdgeInsets.all(AppSpacing.s12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tokens.backdropTop, tokens.backdropBottom],
          ),
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(
            color: tokens.glassBorder,
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isMedium)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.appTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: tokens.accentOnSurface,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    if (settings.showSyncTime)
                      Flexible(
                        child: Text(
                          l10n.time_now,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: tokens.textSecondary,
                                  ),
                        ),
                      ),
                  ],
                ),
              ),
            if (settings.showNoteBubble)
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.s8),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: AppSpacing.s8,
                ),
                decoration: BoxDecoration(
                  color: tokens.sheetSurface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: tokens.accent),
                ),
                child: Text(
                  'وحشتيني',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: tokens.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: Directionality(
                      textDirection: Directionality.of(context),
                      child: _PreviewAvatar(
                        avatarType: partnerAvatar,
                        name: partnerName,
                        tokens: tokens,
                        size: isMedium ? 64 : 52,
                        showAvailability: settings.showAvailability,
                        showLabels: settings.showLabels && isMedium,
                        dotColor: tokens.canCall,
                        availText: localizedAvailability(
                          l10n,
                          AvailabilityId.canCall,
                          avatarType: partnerAvatar,
                        ),
                        statusText:
                            '${localizedActivity(l10n, ActivityId.studying, avatarType: partnerAvatar)} · ${localizedMood(l10n, MoodId.normal, avatarType: partnerAvatar)}',
                        activity: ActivityId.studying,
                        mood: MoodId.normal,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
                    child: Icon(
                      AppIcons.heartFill,
                      size: isMedium ? 18 : 14,
                      color: isLight ? tokens.accent : tokens.accentOnSurface,
                    ),
                  ),
                  Expanded(
                    child: Directionality(
                      textDirection: Directionality.of(context),
                      child: _PreviewAvatar(
                        avatarType: myAvatar,
                        name: myName,
                        tokens: tokens,
                        size: isMedium ? 64 : 52,
                        showAvailability: settings.showAvailability,
                        showLabels: settings.showLabels && isMedium,
                        dotColor: tokens.available,
                        availText: localizedAvailability(
                          l10n,
                          AvailabilityId.available,
                          avatarType: myAvatar,
                        ),
                        statusText:
                            '${localizedActivity(l10n, ActivityId.coding, avatarType: myAvatar)} · ${localizedMood(l10n, MoodId.happy, avatarType: myAvatar)}',
                        activity: ActivityId.coding,
                        mood: MoodId.happy,
                      ),
                    ),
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

class _PreviewAvatar extends StatelessWidget {
  const _PreviewAvatar({
    required this.avatarType,
    required this.name,
    required this.tokens,
    required this.size,
    required this.showAvailability,
    required this.showLabels,
    required this.dotColor,
    required this.availText,
    required this.statusText,
    required this.activity,
    required this.mood,
  });

  final AvatarType avatarType;
  final String name;
  final StarryTokens tokens;
  final double size;
  final bool showAvailability;
  final bool showLabels;
  final Color dotColor;
  final String availText;
  final String statusText;
  final ActivityId activity;
  final MoodId mood;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: CharacterRenderer(
            avatarType: avatarType,
            activity: activity,
            mood: mood,
            size: size,
            animate: false,
          ),
        ),
        const SizedBox(height: AppSpacing.s8),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: tokens.textPrimary,
                fontWeight: FontWeight.w700,
              ),
        ),
        if (showAvailability && showLabels) ...[
          const SizedBox(height: AppSpacing.s8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s8,
              vertical: 0,
            ),
            decoration: BoxDecoration(
              color: tokens.pillSurface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: dotColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Flexible(
                  child: Text(
                    availText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: tokens.textPrimary,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (showLabels) ...[
          const SizedBox(height: AppSpacing.s8),
          Text(
            statusText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: tokens.textSecondary,
                ),
          ),
        ],
      ],
    );
  }
}
