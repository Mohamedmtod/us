import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../providers/locale_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _unpair(BuildContext context, WidgetRef ref, String coupleId) async {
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
    final couple = ref.watch(currentCoupleProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.midnightNavy, AppColors.deepPineTeal],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: Text(l10n.settingsProfile),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/profile'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.language),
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
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (couple != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.link_off),
                  title: Text(l10n.settingsUnpair),
                  onTap: () => _unpair(context, ref, couple.id),
                ),
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () async {
                await ref.read(authProvider.notifier).signOut();
                ref.invalidate(currentProfileProvider);
                ref.invalidate(currentCoupleProvider);
                if (context.mounted) context.go('/auth/login');
              },
              icon: const Icon(Icons.logout),
              label: Text(l10n.settingsSignOut),
            ),
          ],
        ),
      ),
    );
  }
}
