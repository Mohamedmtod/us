import 'package:between_us/core/theme/app_icons.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/activity_ids.dart';
import '../../../core/constants/interaction_types.dart';
import '../../../core/constants/mood_ids.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../core/utils/timestamp_formatter.dart';
import '../../../data/models/interaction_model.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/character_scene_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../providers/diagnostics_provider.dart';
import '../../../providers/interactions_provider.dart';
import '../../../providers/notifications_provider.dart';
import '../../../providers/outfit_color_provider.dart';
import '../../../shared/animations/motion_policy.dart';
import '../../../shared/utils/app_haptics.dart';
import '../../../shared/widgets/inline_error_banner.dart';
import '../../../shared/widgets/starry_app_bar.dart';
import '../../../shared/widgets/starry_backdrop.dart';
import '../../characters/presentation/character_renderer.dart';
import 'interactions_section.dart';

class InteractionDetailScreen extends ConsumerStatefulWidget {
  const InteractionDetailScreen({super.key, required this.interactionId});

  final String interactionId;

  @override
  ConsumerState<InteractionDetailScreen> createState() =>
      _InteractionDetailScreenState();
}

class _InteractionDetailScreenState
    extends ConsumerState<InteractionDetailScreen> {
  bool _sendingBack = false;
  bool _sentBack = false;
  String? _error;

  String? _togetherAssetFor(
    CoupleInteraction? item, {
    AvatarType? requesterAvatar,
  }) {
    if (item == null) return null;
    switch (item.interactionType) {
      case InteractionType.imHere:
        return 'assets/characters/rendered/together_im_here.png';
      case InteractionType.hug:
        return 'assets/characters/rendered/together_hug.png';
      case InteractionType.kiss:
        final gesture = CharacterSceneResolver.gestureNameForMoment(
          type: InteractionType.kiss,
          variant: item.variant,
          isReject: false,
          requesterAvatar: requesterAvatar,
        );
        return '${CharacterSceneResolver.assetPrefix}together_$gesture.png';
      case InteractionType.goodNight:
        return 'assets/characters/rendered/together_sleeping.png';
      case InteractionType.cheerUp:
      case InteractionType.thinkingOfYou:
        return null;
    }
  }

  Future<void> _sendBack(CoupleInteraction item) async {
    final userId = ref.read(currentUserIdProvider);
    final couple = ref.read(currentCoupleProvider).valueOrNull;
    if (userId == null || couple == null || !couple.isPaired) return;
    final receiverId = couple.partnerIdFor(userId);
    if (receiverId == null) return;

    setState(() {
      _sendingBack = true;
      _error = null;
    });
    AppHaptics.confirm();

    try {
      final created =
          await ref.read(interactionsRepositoryProvider).sendInteraction(
                coupleId: couple.id,
                receiverId: receiverId,
                type: item.interactionType,
                variant: item.variant,
              );
      ref.invalidate(interactionsProvider);
      unawaited(
        ref.read(notificationsRepositoryProvider).dispatchPush(
              'interaction',
              subtype: item.interactionType.id,
              interactionId: created.id,
              interactionType: item.interactionType.id,
              variant: item.variant?.id,
              status: created.status.id,
            ),
      );
      if (mounted) {
        setState(() {
          _sendingBack = false;
          _sentBack = true;
        });
      }
    } catch (e, st) {
      ref.reportError('interactions.detail_send_back', e, stack: st);
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _sendingBack = false;
          _error = localizedErrorMessage(l10n, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.starry;
    final list = ref.watch(interactionsProvider).valueOrNull ?? const [];
    final item = list.where((i) => i.id == widget.interactionId).firstOrNull;
    final myProfile = ref.watch(currentProfileProvider).valueOrNull;
    final partnerProfile = ref.watch(partnerProfileProvider).valueOrNull;
    final myOutfit = ref.watch(myOutfitColorsProvider);
    final partnerOutfit = ref.watch(partnerOutfitColorsProvider);
    final isGirl = myProfile?.avatarType == AvatarType.girl;
    final boyOutfit = isGirl ? partnerOutfit : myOutfit;
    final girlOutfit = isGirl ? myOutfit : partnerOutfit;
    final shouldAnimate = MotionPolicy.shouldAnimate(
      context,
      profileReduceMotion: myProfile?.reduceMotion ?? false,
      appResumed: ref.watch(appLifecycleResumedProvider),
    );
    final togetherAsset = _togetherAssetFor(
      item,
      requesterAvatar: item == null
          ? null
          : (item.senderId == myProfile?.id
              ? (myProfile?.avatarType ?? AvatarType.boy)
              : (partnerProfile?.avatarType ??
                  (isGirl ? AvatarType.boy : AvatarType.girl))),
    );
    final now = DateTime.now().toUtc();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: StarryAppBar(title: l10n.interactionDetailTitle),
      body: StarryBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.s24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.s24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (togetherAsset != null)
                          Center(
                            child: ExcludeSemantics(
                              child: TogetherCharacterRenderer(
                                activity: ActivityId.relaxing,
                                explicitAsset: togetherAsset,
                                size: 176,
                                animate: shouldAnimate,
                                boyOutfit: boyOutfit,
                                girlOutfit: girlOutfit,
                              ),
                            ),
                          )
                        else if (item != null)
                          ExcludeSemantics(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CharacterRenderer(
                                  avatarType: AvatarType.boy,
                                  activity: ActivityId.relaxing,
                                  mood: item.interactionType ==
                                          InteractionType.thinkingOfYou
                                      ? MoodId.missingYou
                                      : MoodId.happy,
                                  size: 112,
                                  animate: shouldAnimate,
                                  outfitColors: boyOutfit,
                                ),
                                const SizedBox(width: AppSpacing.s8),
                                CharacterRenderer(
                                  avatarType: AvatarType.girl,
                                  activity: ActivityId.relaxing,
                                  mood: item.interactionType ==
                                          InteractionType.thinkingOfYou
                                      ? MoodId.missingYou
                                      : MoodId.happy,
                                  size: 112,
                                  animate: shouldAnimate,
                                  outfitColors: girlOutfit,
                                ),
                              ],
                            ),
                          )
                        else
                          ExcludeSemantics(
                            child: Icon(
                              AppIcons.heartFill,
                              size: 56,
                              color: tokens.accent,
                            ),
                          ),
                        const SizedBox(height: AppSpacing.s16),
                        Text(
                          item != null
                              ? () {
                                  final senderIsGirl =
                                      item.senderId == myProfile?.id
                                          ? isGirl
                                          : (partnerProfile?.avatarType ==
                                                  AvatarType.girl ||
                                              (partnerProfile == null &&
                                                  !isGirl));
                                  return localizedInteraction(
                                    l10n,
                                    item.interactionType,
                                    isGirl: senderIsGirl,
                                  );
                                }()
                              : l10n.interactionDetailTitle,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        if (item != null) ...[
                          const SizedBox(height: AppSpacing.s8),
                          Text(
                            '${partnerProfile?.displayName ?? "..."} · ${TimestampFormatter.formatAge(createdAt: item.createdAt, nowLabel: l10n.time_now, minutesAgo: l10n.time_minutes_ago, hoursAgo: l10n.time_hours_ago, daysAgo: l10n.time_days_ago, now: now)}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: tokens.textSecondary),
                            textAlign: TextAlign.center,
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: AppSpacing.s12),
                            InlineErrorBanner(message: _error!),
                          ],
                          const SizedBox(height: AppSpacing.s24),
                          FilledButton.icon(
                            onPressed: (_sendingBack || _sentBack)
                                ? null
                                : () => _sendBack(item),
                            icon: ExcludeSemantics(
                              child: Icon(
                                _sentBack
                                    ? AppIcons.check
                                    : interactionIcon(item.interactionType),
                              ),
                            ),
                            label: Text(
                              _sentBack
                                  ? l10n.interactionActionSent
                                  : localizedInteractionActionCta(
                                      l10n,
                                      item.interactionType,
                                      variant: item.variant,
                                      viewerIsGirl: isGirl,
                                    ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
