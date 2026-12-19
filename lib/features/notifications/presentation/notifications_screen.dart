import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/diagnostics_provider.dart';
import '../../../providers/notifications_provider.dart';
import '../../../shared/widgets/inline_error_banner.dart';
import '../../../shared/widgets/starry_app_bar.dart';
import '../../../shared/widgets/starry_backdrop.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  String? _error;

  Future<void> _update({
    bool? notesEnabled,
    bool? interactionsEnabled,
    bool? statusEnabled,
  }) async {
    setState(() => _error = null);
    try {
      await ref.read(notificationPrefsProvider.notifier).updatePreferences(
            notesEnabled: notesEnabled,
            interactionsEnabled: interactionsEnabled,
            statusNotificationsEnabled: statusEnabled,
          );
    } catch (e, st) {
      ref.reportError('notifications.update_prefs', e, stack: st);
      if (mounted) {
        setState(
          () =>
              _error = localizedErrorMessage(AppLocalizations.of(context)!, e),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final prefs = ref.watch(notificationPrefsProvider);
    final isGirl =
        ref.watch(currentProfileProvider).valueOrNull?.avatarType ==
            AvatarType.girl;
    final isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: StarryAppBar(title: l10n.settingsNotificationsTitle),
      body: StarryBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          Icons.info_outline_rounded,
                          color: context.starry.accentOnSurface,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isGirl
                              ? l10n.notificationsIndependentHint_girl
                              : l10n.notificationsIndependentHint,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const ExcludeSemantics(
                        child: Icon(Icons.edit_note_rounded),
                      ),
                      title: Text(l10n.notificationsNotesTitle),
                      subtitle: Text(
                        isGirl
                            ? l10n.notificationsNotesSubtitle_girl
                            : l10n.notificationsNotesSubtitle,
                      ),
                      value: prefs.notesEnabled,
                      onChanged: (value) => _update(notesEnabled: value),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const ExcludeSemantics(
                        child: Icon(Icons.favorite_border_rounded),
                      ),
                      title: Text(l10n.notificationsInteractionsTitle),
                      subtitle: Text(
                        isGirl
                            ? l10n.notificationsInteractionsSubtitle_girl
                            : l10n.notificationsInteractionsSubtitle,
                      ),
                      value: prefs.interactionsEnabled,
                      onChanged: (value) =>
                          _update(interactionsEnabled: value),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const ExcludeSemantics(
                        child: Icon(Icons.auto_awesome_outlined),
                      ),
                      title: Text(l10n.notificationsStatusTitle),
                      subtitle: Text(
                        isGirl
                            ? l10n.notificationsStatusSubtitle_girl
                            : l10n.notificationsStatusSubtitle,
                      ),
                      value: prefs.statusNotificationsEnabled,
                      onChanged: (value) => _update(statusEnabled: value),
                    ),
                  ],
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                InlineErrorBanner(message: _error!),
              ],
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        isAndroid
                            ? Icons.notifications_active_outlined
                            : Icons.notifications_none_rounded,
                        size: 16,
                        color: context.starry.accentOnSurface,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        isAndroid
                            ? l10n.notificationsChannelAndroid
                            : l10n.notificationsChannelIos,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: context.starry.textSecondary,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
