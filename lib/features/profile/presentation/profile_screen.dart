import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../shared/widgets/starry_app_bar.dart';
import '../../../shared/widgets/starry_backdrop.dart';
import 'widgets/birth_date_card.dart';
import '../../characters/data/outfit_recolor_service.dart';
import '../../characters/presentation/character_renderer.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  AvatarType? _avatarType;
  DateTime? _birthDate;
  bool _initialized = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _syncFromProfile(UserProfile profile) {
    if (_initialized) return;
    _initialized = true;
    _nameController.text = profile.displayName;
    _avatarType = profile.avatarType;
    _birthDate = profile.birthDate;
  }

  Future<void> _save(UserProfile existing) async {
    if (_nameController.text.trim().isEmpty) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(profileRepositoryProvider).upsertProfile(
            existing.copyWith(
              displayName: _nameController.text.trim(),
              avatarType: _avatarType ?? existing.avatarType,
              birthDate: _birthDate,
              clearBirthDate: _birthDate == null,
            ),
          );
      ref.invalidate(currentProfileProvider);
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsDeleteAccount),
        content: Text(l10n.settingsDeleteConfirm),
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
            child: Text(l10n.button_delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(authProvider.notifier).deleteAccount();
    if (!mounted) return;
    ref.invalidate(currentProfileProvider);
    ref.invalidate(currentCoupleProvider);
    context.go('/auth/login');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profileAsync = ref.watch(currentProfileProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: StarryAppBar(title: l10n.settingsProfile),
      body: StarryBackdrop(
        child: SafeArea(
          child: profileAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(l10n.error_sync_failed)),
            data: (profile) {
              if (profile == null) {
                return const Center(child: CircularProgressIndicator());
              }
              _syncFromProfile(profile);
              final activeAvatar = _avatarType ?? profile.avatarType;

              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Center(
                    child: CharacterRenderer(
                      avatarType: activeAvatar,
                      size: 120,
                      outfitColors: activeAvatar == profile.avatarType
                          ? OutfitColorSet.fromProfile(profile)
                          : const OutfitColorSet(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nameController,
                    decoration:
                        InputDecoration(labelText: l10n.onboardingNameHint),
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<AvatarType>(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return context.starry.accent;
                        }
                        return context.starry.glassSurface;
                      }),
                      foregroundColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return context.starry.onAccent;
                        }
                        return context.starry.textPrimary;
                      }),
                    ),
                    segments: [
                      ButtonSegment(
                        value: AvatarType.boy,
                        label: Text(l10n.characterBoyLabel),
                      ),
                      ButtonSegment(
                        value: AvatarType.girl,
                        label: Text(l10n.characterGirlLabel),
                      ),
                    ],
                    selected: {activeAvatar},
                    onSelectionChanged: (s) =>
                        setState(() => _avatarType = s.first),
                  ),
                  const SizedBox(height: 16),
                  BirthDateCard(
                    birthDate: _birthDate,
                    onClear: () => setState(() => _birthDate = null),
                    onPick: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _birthDate ?? DateTime(2000, 1, 1),
                        firstDate: DateTime(1950),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setState(() => _birthDate = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _isSaving ? null : () => _save(profile),
                    child: Text(l10n.save),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: context.starry.errorSurface,
                      foregroundColor: context.starry.errorText,
                      side: BorderSide(color: context.starry.errorBorder),
                    ),
                    onPressed: _deleteAccount,
                    icon: const ExcludeSemantics(
                      child: Icon(AppIcons.deleteForever),
                    ),
                    label: Text(l10n.settingsDeleteAccount),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
