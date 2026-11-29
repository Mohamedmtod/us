import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/colors.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../characters/presentation/character_renderer.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final myProfile = ref.watch(currentProfileProvider).valueOrNull;
    final partnerProfile = ref.watch(partnerProfileProvider).valueOrNull;
    final couple = ref.watch(currentCoupleProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeDay1Title),
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.midnightNavy, AppColors.deepPineTeal],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(currentProfileProvider);
              ref.invalidate(currentCoupleProvider);
              ref.invalidate(partnerProfileProvider);
            },
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 24,
                      horizontal: 16,
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _CharacterSlot(
                              name: myProfile?.displayName ?? '...',
                              avatarType:
                                  myProfile?.avatarType ?? AvatarType.boy,
                            ),
                            const Icon(
                              Icons.favorite_rounded,
                              color: AppColors.primaryLavender,
                              size: 28,
                            ),
                            _CharacterSlot(
                              name: partnerProfile?.displayName ?? '...',
                              avatarType: partnerProfile?.avatarType ??
                                  (myProfile?.avatarType == AvatarType.boy
                                      ? AvatarType.girl
                                      : AvatarType.boy),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          partnerProfile != null
                              ? l10n.homePairedWith(partnerProfile.displayName)
                              : (couple?.isPaired == true
                                  ? l10n.homeDay1Title
                                  : l10n.homeWaitingPartnerCard),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.auto_awesome,
                      color: AppColors.primaryLavender,
                    ),
                    title: Text(l10n.homeDay1Banner),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CharacterSlot extends StatelessWidget {
  const _CharacterSlot({
    required this.name,
    required this.avatarType,
  });

  final String name;
  final AvatarType avatarType;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CharacterRenderer(avatarType: avatarType, size: 110),
        const SizedBox(height: 10),
        Text(
          name,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
