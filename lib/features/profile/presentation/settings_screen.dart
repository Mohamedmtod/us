import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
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
                              Icons.check_circle_rounded,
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
              for (final option in [
                (
                  preset: AppThemePreset.dark,
                  title: l10n.appearanceDark,
                  subtitle: l10n.appearanceDarkSubtitle,
                  dot: StarryTokens.dark.backdropBottom,
                ),
                (
                  preset: AppThemePreset.light,
                  title: l10n.appearanceLight,
                  subtitle: l10n.appearanceLightSubtitle,
                  dot: StarryTokens.light.backdropBottom,
                ),
                (
                  preset: AppThemePreset.modernTwilight,
                  title: l10n.appearanceModernTwilight,
                  subtitle: l10n.appearanceModernTwilightSubtitle,
                  dot: StarryTokens.modernTwilight.backdropBottom,
                ),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                  child: Card(
                    child: ListTile(
                      leading: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: option.dot,
                          shape: BoxShape.circle,
                          border: Border.all(color: tokens.controlBorder),
                        ),
                      ),
                      title: Text(option.title),
                      subtitle: Text(option.subtitle),
                      trailing: currentPreset == option.preset
                          ? Icon(
                              Icons.check_circle_rounded,
                              color: tokens.accentOnSurface,
                            )
                          : null,
                      onTap: () {
                        ref
                            .read(themePresetProvider.notifier)
                            .setPreset(option.preset);
                        ref.read(themeModeProvider.notifier).setMode(
                              option.preset == AppThemePreset.light
                                  ? ThemeMode.light
                                  : ThemeMode.dark,
                            );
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final themePreset = ref.watch(themePresetProvider);
    final effectivePreset = themeMode == ThemeMode.light
        ? AppThemePreset.light
        : themePreset;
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
                        child: Icon(Icons.person_outline),
                      ),
                      title: Text(l10n.settingsProfile),
                      trailing: const ExcludeSemantics(
                        child: Icon(Icons.chevron_right),
                      ),
                      onTap: () => context.push('/profile'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const ExcludeSemantics(
                        child: Icon(Icons.checkroom_rounded),
                      ),
                      title: Text(l10n.outfitColorsTitle),
                      subtitle: Text(
                        isGirl
                            ? l10n.outfitColorsSubtitle_girl
                            : l10n.outfitColorsSubtitle,
                      ),
                      trailing: const ExcludeSemantics(
                        child: Icon(Icons.chevron_right),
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
                        child: Icon(Icons.language),
                      ),
                      title: Text(l10n.settingsLanguage),
                      subtitle: Text(
                        locale.languageCode == 'ar' ? 'العربية' : 'English',
                      ),
                      trailing: const ExcludeSemantics(
                        child: Icon(Icons.chevron_right),
                      ),
                      onTap: () => _showLanguageSheet(context, ref, locale),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const ExcludeSemantics(
                        child: Icon(Icons.brightness_6_outlined),
                      ),
                      title: Text(l10n.settingsAppearance),
                      subtitle: Text(
                        effectivePreset == AppThemePreset.light
                            ? l10n.appearanceLight
                            : (effectivePreset == AppThemePreset.modernTwilight
                                ? l10n.appearanceModernTwilight
                                : l10n.appearanceDark),
                      ),
                      trailing: const ExcludeSemantics(
                        child: Icon(Icons.chevron_right),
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
                        child: Icon(Icons.notifications_outlined),
                      ),
                      title: Text(l10n.settingsNotificationsTitle),
                      subtitle: Text(
                        isGirl
                            ? l10n.settingsNotificationsSubtitle_girl
                            : l10n.settingsNotificationsSubtitle,
                      ),
                      trailing: const ExcludeSemantics(
                        child: Icon(Icons.chevron_right),
                      ),
                      onTap: () => context.push('/notifications'),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const ExcludeSemantics(
                        child: Icon(Icons.visibility_off_outlined),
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
                        child: Icon(Icons.motion_photos_pause_outlined),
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
                        child: Icon(Icons.people_outline_rounded),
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
                          child: Icon(Icons.mark_email_read_outlined),
                        ),
                        title: Text(l10n.settingsReplayWelcome),
                        trailing: const ExcludeSemantics(
                          child: Icon(Icons.chevron_right),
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
                        Icons.link_off,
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
                icon: const ExcludeSemantics(child: Icon(Icons.logout)),
                label: Text(l10n.settingsSignOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
