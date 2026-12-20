import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/diagnostics_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../shared/widgets/inline_error_banner.dart';
import '../../../shared/widgets/starry_app_bar.dart';
import '../../../shared/widgets/starry_backdrop.dart';
import '../../characters/presentation/character_renderer.dart';
import 'onboarding_state.dart';

class CharacterSelectScreen extends ConsumerStatefulWidget {
  const CharacterSelectScreen({super.key});

  @override
  ConsumerState<CharacterSelectScreen> createState() =>
      _CharacterSelectScreenState();
}

class _CharacterSelectScreenState extends ConsumerState<CharacterSelectScreen> {
  AvatarType _selected = AvatarType.boy;
  bool _isSaving = false;
  String? _error;

  Future<void> _saveProfile() async {
    final user = ref.read(authProvider);
    if (user == null) {
      context.go('/auth/login');
      return;
    }

    final draft = ref.read(onboardingDraftProvider);
    final displayName = draft.displayName.trim();
    if (displayName.isEmpty) {
      context.go('/onboarding/display_name');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      await ref.read(profileRepositoryProvider).upsertProfile(
            UserProfile(
              id: user.id,
              displayName: displayName,
              avatarType: _selected,
              birthDate: draft.birthDate,
            ),
          );
      if (!mounted) return;
      ref.invalidate(currentProfileProvider);
      context.go('/pairing/create');
    } catch (e, st) {
      ref.reportError('onboarding.save_profile', e, stack: st);
      if (!mounted) return;
      setState(
        () => _error = localizedErrorMessage(AppLocalizations.of(context)!, e),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: StarryAppBar(
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(AppIcons.arrowBack),
          onPressed: () => context.go('/onboarding/display_name'),
        ),
      ),
      body: StarryBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.onboardingCharacterTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    RadioGroup<AvatarType>(
                      groupValue: _selected,
                      onChanged: (value) {
                        if (value != null) setState(() => _selected = value);
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: _CharacterCard(
                              avatarType: AvatarType.boy,
                              label: l10n.characterBoyLabel,
                              selected: _selected == AvatarType.boy,
                              onTap: () =>
                                  setState(() => _selected = AvatarType.boy),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _CharacterCard(
                              avatarType: AvatarType.girl,
                              label: l10n.characterGirlLabel,
                              selected: _selected == AvatarType.girl,
                              onTap: () =>
                                  setState(() => _selected = AvatarType.girl),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      InlineErrorBanner(message: _error!),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _isSaving ? null : _saveProfile,
                      child: _isSaving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.onboardingContinue),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.avatarType,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AvatarType avatarType;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final borderColor =
        selected ? context.starry.accent : context.starry.controlBorder;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: Material(
        color: scheme.surface.withValues(alpha: selected ? 0.96 : 0.65),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor, width: selected ? 2.4 : 1),
            ),
            child: Column(
              children: [
                // The avatar fills most of the card; it must not swallow taps
                // (SquishBounceWrapper has its own opaque GestureDetector).
                ExcludeSemantics(
                  child: IgnorePointer(
                    child: CharacterRenderer(avatarType: avatarType, size: 112),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Radio<AvatarType>(value: avatarType),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 2,
                        softWrap: true,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
