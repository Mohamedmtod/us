import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../core/theme/theme.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/character_scene_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../../providers/theme_mode_provider.dart';
import '../../../shared/widgets/starry_app_bar.dart';
import '../../../shared/widgets/starry_backdrop.dart';
import '../../characters/presentation/outfit_color_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _unpair(
    BuildContext context,
    WidgetRef ref,
    String coupleId,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsUnpair),
        content: Text(l10n.settingsUnpairConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, kMinTouchTarget),
              backgroundColor: ctx.starry.errorSurface,
              foregroundColor: ctx.starry.errorText,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.settingsUnpair),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(coupleRepositoryProvider).unpairCouple(coupleId);
    ref.invalidate(currentCoupleProvider);
    if (context.mounted) context.go('/pairing/create');
  }

  Future<void> _showLanguageSheet(
    BuildContext context,
    WidgetRef ref,
    Locale currentLocale,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.starry;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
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
                l10n.settingsLanguage,
                textAlign: TextAlign.center,
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppSpacing.s16),
              for (final option in [
                (code: 'ar', label: 'العربية'),
                (code: 'en', label: 'English'),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                  child: Card(
                    child: ListTile(
                      title: Text(option.label),
                      trailing: currentLocale.languageCode == option.code
                          ? Icon(
                              AppIcons.checkCircle,
                              color: tokens.accentOnSurface,
                            )
                          : null,
                      onTap: () {
                        ref.read(localeProvider.notifier).state =
                            Locale(option.code);
                        Navigator.of(ctx).pop();
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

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

  String _presetSubtitle(AppLocalizations l10n, AppThemePreset preset) {
    switch (preset) {
      case AppThemePreset.dark:
        return l10n.appearanceDarkSubtitle;
      case AppThemePreset.modernTwilight:
        return l10n.appearanceModernTwilightSubtitle;
      case AppThemePreset.royalNavy:
        return l10n.appearanceRoyalNavySubtitle;
      case AppThemePreset.oceanNight:
        return l10n.appearanceOceanNightSubtitle;
      case AppThemePreset.velvetRose:
        return l10n.appearanceVelvetRoseSubtitle;
      case AppThemePreset.mochaNight:
        return l10n.appearanceMochaNightSubtitle;
      case AppThemePreset.azureBreeze:
        return l10n.appearanceAzureBreezeSubtitle;
      case AppThemePreset.light:
        return l10n.appearanceLightSubtitle;
      case AppThemePreset.warmIvory:
        return l10n.appearanceWarmIvorySubtitle;
      case AppThemePreset.sageMorning:
        return l10n.appearanceSageMorningSubtitle;
      case AppThemePreset.peachGlow:
        return l10n.appearancePeachGlowSubtitle;
    }
  }

  Future<void> _showThemeSheet(
    BuildContext context,
    WidgetRef ref,
    AppThemePreset currentPreset,
    bool isGirl,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.starry;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        final useSingleColumn =
            MediaQuery.textScalerOf(ctx).scale(1) > 1.3 ||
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
                    l10n.settingsAppearance,
                    textAlign: TextAlign.center,
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    isGirl
                        ? l10n.settingsAppearanceSubtitle_girl
                        : l10n.settingsAppearanceSubtitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                          color: tokens.textSecondary,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  _buildThemeSectionHeader(
                    ctx,
                    icon: AppIcons.moonFill,
                    label: l10n.appearanceSectionDark,
                    tokens: tokens,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  _buildThemePresetList(
                    ctx,
                    ref,
                    l10n,
                    tokens,
                    presets: darkPresets,
                    currentPreset: currentPreset,
                    useSingleColumn: useSingleColumn,
                  ),
                  const SizedBox(height: AppSpacing.s24),
                  _buildThemeSectionHeader(
                    ctx,
                    icon: AppIcons.sunFill,
                    label: l10n.appearanceSectionLight,
                    tokens: tokens,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  _buildThemePresetList(
                    ctx,
                    ref,
                    l10n,
                    tokens,
                    presets: lightPresets,
                    currentPreset: currentPreset,
                    useSingleColumn: useSingleColumn,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildThemeSectionHeader(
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

  Widget _buildThemePresetList(
    BuildContext ctx,
    WidgetRef ref,
    AppLocalizations l10n,
    StarryTokens tokens, {
    required List<AppThemePreset> presets,
    required AppThemePreset currentPreset,
    required bool useSingleColumn,
  }) {
    if (useSingleColumn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final preset in presets) ...[
            _buildThemeSwatchCard(
              ctx,
              ref,
              l10n,
              tokens,
              preset: preset,
              currentPreset: currentPreset,
            ),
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
        mainAxisExtent: 136,
      ),
      itemBuilder: (ctx, index) => _buildThemeSwatchCard(
        ctx,
        ref,
        l10n,
        tokens,
        preset: presets[index],
        currentPreset: currentPreset,
      ),
    );
  }

  Widget _buildThemeSwatchCard(
    BuildContext ctx,
    WidgetRef ref,
    AppLocalizations l10n,
    StarryTokens tokens, {
    required AppThemePreset preset,
    required AppThemePreset currentPreset,
  }) {
    final swatchTokens = AppTheme.tokensForPreset(preset);
    final isSelected = currentPreset == preset;
    return Material(
      color: tokens.glassSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(
          color: isSelected ? tokens.accent : tokens.controlBorder,
          width: isSelected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          ref.read(themePresetProvider.notifier).setPreset(preset);
          Navigator.of(ctx).pop();
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 28,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            swatchTokens.backdropTop,
                            swatchTokens.backdropBottom,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        border: Border.all(
                          color: swatchTokens.controlBorder,
                        ),
                      ),
                      alignment: AlignmentDirectional.centerEnd,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s8,
                      ),
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: swatchTokens.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: AppSpacing.s8),
                    Icon(
                      AppIcons.checkCircle,
                      size: 20,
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
                style: Theme.of(ctx)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                _presetSubtitle(l10n, preset),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(ctx)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: tokens.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final effectivePreset = ref.watch(themePresetProvider);
    final couple = ref.watch(currentCoupleProvider).valueOrNull;
    final profile = ref.watch(currentProfileProvider).valueOrNull;
    final isGirl = profile?.avatarType == AvatarType.girl;
    final togetherEnabled = ref.watch(togetherModeEnabledProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: StarryAppBar(title: l10n.settingsTitle),
      body: StarryBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const ExcludeSemantics(
                        child: Icon(AppIcons.person),
                      ),
                      title: Text(l10n.settingsProfile),
                      trailing: const ExcludeSemantics(
                        child: Icon(AppIcons.chevron),
                      ),
                      onTap: () => context.push('/profile'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const ExcludeSemantics(
                        child: Icon(AppIcons.wardrobe),
                      ),
                      title: Text(l10n.outfitColorsTitle),
                      subtitle: Text(
                        isGirl
                            ? l10n.outfitColorsSubtitle_girl
                            : l10n.outfitColorsSubtitle,
                      ),
                      trailing: const ExcludeSemantics(
                        child: Icon(AppIcons.chevron),
                      ),
                      onTap: profile == null
                          ? null
                          : () => showOutfitColorSheet(
                                context,
                                profile: profile,
                              ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const ExcludeSemantics(
                        child: Icon(AppIcons.language),
                      ),
                      title: Text(l10n.settingsLanguage),
                      subtitle: Text(
                        locale.languageCode == 'ar' ? 'العربية' : 'English',
                      ),
                      trailing: const ExcludeSemantics(
                        child: Icon(AppIcons.chevron),
                      ),
                      onTap: () => _showLanguageSheet(context, ref, locale),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const ExcludeSemantics(
                        child: Icon(AppIcons.brightness),
                      ),
                      title: Text(l10n.settingsAppearance),
                      subtitle: Text(
                        _presetTitle(l10n, effectivePreset),
                      ),
                      trailing: const ExcludeSemantics(
                        child: Icon(AppIcons.chevron),
                      ),
                      onTap: () => _showThemeSheet(
                        context,
                        ref,
                        effectivePreset,
                        isGirl,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const ExcludeSemantics(
                        child: Icon(AppIcons.widget),
                      ),
                      title: Text(l10n.settingsWidget),
                      subtitle: Text(l10n.settingsWidgetSubtitle),
                      trailing: const ExcludeSemantics(
                        child: Icon(AppIcons.chevron),
                      ),
                      onTap: () => context.push('/widget_settings'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const ExcludeSemantics(
                        child: Icon(AppIcons.notifications),
                      ),
                      title: Text(l10n.settingsNotificationsTitle),
                      subtitle: Text(
                        isGirl
                            ? l10n.settingsNotificationsSubtitle_girl
                            : l10n.settingsNotificationsSubtitle,
                      ),
                      trailing: const ExcludeSemantics(
                        child: Icon(AppIcons.chevron),
                      ),
                      onTap: () => context.push('/notifications'),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const ExcludeSemantics(
                        child: Icon(AppIcons.visibilityOff),
                      ),
                      title: Text(l10n.settingsHideActivity),
                      subtitle: Text(
                        isGirl
                            ? l10n.settingsHideActivitySubtitle_girl
                            : l10n.settingsHideActivitySubtitle,
                      ),
                      value: profile?.hideActivity ?? false,
                      onChanged: profile == null
                          ? null
                          : (value) async {
                              await ref
                                  .read(profileRepositoryProvider)
                                  .upsertProfile(
                                    profile.copyWith(hideActivity: value),
                                  );
                              ref.invalidate(currentProfileProvider);
                            },
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const ExcludeSemantics(
                        child: Icon(AppIcons.motionPause),
                      ),
                      title: Text(l10n.settingsReduceMotion),
                      subtitle: Text(l10n.settingsReduceMotionSubtitle),
                      value: profile?.reduceMotion ?? false,
                      onChanged: profile == null
                          ? null
                          : (value) async {
                              await ref
                                  .read(profileRepositoryProvider)
                                  .upsertProfile(
                                    profile.copyWith(reduceMotion: value),
                                  );
                              ref.invalidate(currentProfileProvider);
                            },
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const ExcludeSemantics(
                        child: Icon(AppIcons.people),
                      ),
                      title: Text(l10n.settingsTogetherMode),
                      subtitle: Text(l10n.settingsTogetherModeSubtitle),
                      value: togetherEnabled,
                      onChanged: (value) => ref
                          .read(togetherModeEnabledProvider.notifier)
                          .setEnabled(value),
                    ),
                    if (couple != null && couple.isPaired) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const ExcludeSemantics(
                          child: Icon(AppIcons.markEmailRead),
                        ),
                        title: Text(l10n.settingsReplayWelcome),
                        trailing: const ExcludeSemantics(
                          child: Icon(AppIcons.chevron),
                        ),
                        onTap: () => context.push('/welcome_envelope?replay=1'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  l10n.settingsAccountSection,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: context.starry.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              const SizedBox(height: 8),
              if (couple != null) ...[
                Card(
                  color: context.starry.errorSurface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    side: BorderSide(color: context.starry.errorBorder),
                  ),
                  child: ListTile(
                    leading: ExcludeSemantics(
                      child: Icon(
                        AppIcons.linkOff,
                        color: context.starry.errorText,
                      ),
                    ),
                    title: Text(
                      l10n.settingsUnpair,
                      style: TextStyle(
                        color: context.starry.errorText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () => _unpair(context, ref, couple.id),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(authProvider.notifier).signOut();
                  ref.invalidate(currentProfileProvider);
                  ref.invalidate(currentCoupleProvider);
                  if (context.mounted) context.go('/auth/login');
                },
                icon: const ExcludeSemantics(child: Icon(AppIcons.signOut)),
                label: Text(l10n.settingsSignOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
