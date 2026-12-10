import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/character_scene_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../providers/locale_provider.dart';
import '../../../providers/theme_mode_provider.dart';
import '../../../shared/widgets/starry_backdrop.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _unpair(
    BuildContext context,
    WidgetRef ref,
    String coupleId, {
    required bool isGirl,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsUnpair),
        content: Text(
          isGirl ? l10n.settingsUnpairConfirm_girl : l10n.settingsUnpairConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final couple = ref.watch(currentCoupleProvider).valueOrNull;
    final profile = ref.watch(currentProfileProvider).valueOrNull;
    final isGirl = profile?.avatarType == AvatarType.girl;
    final togetherEnabled = ref.watch(togetherModeEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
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
                        child: Icon(Icons.language),
                      ),
                      title: Text(l10n.settingsLanguage),
                      trailing: Text(
                        locale.languageCode == 'ar' ? 'العربية' : 'English',
                      ),
                      onTap: () {
                        ref.read(localeProvider.notifier).state =
                            locale.languageCode == 'ar'
                                ? const Locale('en')
                                : const Locale('ar');
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const ExcludeSemantics(
                        child: Icon(Icons.brightness_6_outlined),
                      ),
                      title: Text(l10n.settingsAppearance),
                      subtitle: Text(
                        isGirl
                            ? l10n.settingsAppearanceSubtitle_girl
                            : l10n.settingsAppearanceSubtitle,
                      ),
                      trailing: Text(
                        themeMode == ThemeMode.light
                            ? l10n.appearanceLight
                            : l10n.appearanceDark,
                      ),
                      onTap: () {
                        ref.read(themeModeProvider.notifier).setMode(
                              themeMode == ThemeMode.light
                                  ? ThemeMode.dark
                                  : ThemeMode.light,
                            );
                      },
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
                      subtitle: Text(l10n.settingsHideActivitySubtitle),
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
              const SizedBox(height: 16),
              if (couple != null) ...[
                Card(
                  child: ListTile(
                    leading: const ExcludeSemantics(
                      child: Icon(Icons.link_off),
                    ),
                    title: Text(l10n.settingsUnpair),
                    onTap: () => _unpair(context, ref, couple.id, isGirl: isGirl),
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
