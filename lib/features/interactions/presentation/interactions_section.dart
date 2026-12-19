import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/interaction_types.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../core/utils/timestamp_formatter.dart';
import '../../../data/models/interaction_model.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/diagnostics_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../providers/interactions_provider.dart';
import '../../../providers/notifications_provider.dart';
import '../../../shared/animations/floating_feedback_burst.dart';
import '../../../shared/animations/hold_to_send_ripple.dart';
import '../../../shared/animations/motion_policy.dart';
import '../../../shared/utils/app_haptics.dart';
import '../../../shared/widgets/inline_error_banner.dart';

String localizedInteraction(
  AppLocalizations l10n,
  InteractionType type, {
  bool isGirl = false,
}) {
  switch (type) {
    case InteractionType.hug:
      return l10n.interaction_hug;
    case InteractionType.kiss:
      return l10n.interaction_kiss;
    case InteractionType.cheerUp:
      return isGirl ? l10n.interaction_cheer_up_girl : l10n.interaction_cheer_up;
    case InteractionType.imHere:
      return l10n.interaction_im_here;
    case InteractionType.thinkingOfYou:
      return isGirl
          ? l10n.interaction_thinking_of_you_girl
          : l10n.interaction_thinking_of_you;
    case InteractionType.goodNight:
      return isGirl
          ? l10n.interaction_good_night_girl
          : l10n.interaction_good_night;
  }
}

/// Action-specific verb CTA when responding directly to an incoming interaction
/// (e.g. "احضنها 🤍" / "بوسيه 🤍") instead of a generic "بالمثل".
String localizedInteractionActionCta(
  AppLocalizations l10n,
  InteractionType type, {
  KissVariant? variant,
  bool viewerIsGirl = false,
}) {
  switch (type) {
    case InteractionType.hug:
      return viewerIsGirl ? l10n.interactionActionHug_girl : l10n.interactionActionHug;
    case InteractionType.kiss:
      if (variant == KissVariant.head) {
        return viewerIsGirl
            ? l10n.interactionActionKissHead_girl
            : l10n.interactionActionKissHead;
      }
      return viewerIsGirl
          ? l10n.interactionActionKissCheek_girl
          : l10n.interactionActionKissCheek;
    case InteractionType.cheerUp:
      return viewerIsGirl
          ? l10n.interactionActionCheerUp_girl
          : l10n.interactionActionCheerUp;
    case InteractionType.imHere:
      return l10n.interactionActionImHere;
    case InteractionType.thinkingOfYou:
      return viewerIsGirl
          ? l10n.interactionActionThinkingOfYou_girl
          : l10n.interactionActionThinkingOfYou;
    case InteractionType.goodNight:
      return viewerIsGirl
          ? l10n.interactionActionGoodNight_girl
          : l10n.interactionActionGoodNight;
  }
}

IconData interactionIcon(InteractionType type) {
  switch (type) {
    case InteractionType.hug:
      return Icons.volunteer_activism_outlined;
    case InteractionType.kiss:
      return Icons.favorite_rounded;
    case InteractionType.cheerUp:
      return Icons.auto_awesome_outlined;
    case InteractionType.imHere:
      return Icons.handshake_outlined;
    case InteractionType.thinkingOfYou:
      return Icons.cloud_outlined;
    case InteractionType.goodNight:
      return Icons.nights_stay_outlined;
  }
}

class InteractionsSection extends ConsumerStatefulWidget {
  const InteractionsSection({
    super.key,
    required this.now,
  });

  final DateTime now;

  @override
  ConsumerState<InteractionsSection> createState() =>
      _InteractionsSectionState();
}

class _InteractionsSectionState extends ConsumerState<InteractionsSection> {
  bool _isSending = false;
  int _sendBurstCount = 0;
  String? _error;
  VoidCallback? _cancelHaptic;

  @override
  void dispose() {
    _cancelHaptic?.call();
    super.dispose();
  }

  Future<void> _send(InteractionType type) async {
    final userId = ref.read(currentUserIdProvider);
    final couple = ref.read(currentCoupleProvider).valueOrNull;
    if (userId == null || couple == null || !couple.isPaired) return;
    final receiverId = couple.partnerIdFor(userId);
    if (receiverId == null) return;

    KissVariant? variant;
    if (type == InteractionType.kiss) {
      final l10n = AppLocalizations.of(context)!;
      final isGirl =
          ref.read(currentProfileProvider).valueOrNull?.avatarType ==
              AvatarType.girl;
      variant = await showModalBottomSheet<KissVariant>(
        context: context,
        builder: (sheetContext) => SafeArea(
          child: Padding(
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
                  isGirl
                      ? l10n.kissVariantSheetTitle_girl
                      : l10n.kissVariantSheetTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: AppSpacing.s16),
                Card(
                  child: ListTile(
                    minTileHeight: 48,
                    leading: ExcludeSemantics(
                      child: Icon(
                        Icons.favorite_rounded,
                        color: context.starry.accentOnSurface,
                      ),
                    ),
                    title: Text(l10n.kissVariantCheek),
                    trailing: const ExcludeSemantics(
                      child: Icon(Icons.chevron_right_rounded),
                    ),
                    onTap: () {
                      AppHaptics.tap();
                      Navigator.of(sheetContext).pop(KissVariant.cheek);
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                Card(
                  child: ListTile(
                    minTileHeight: 48,
                    leading: ExcludeSemantics(
                      child: Icon(
                        Icons.volunteer_activism_rounded,
                        color: context.starry.accentOnSurface,
                      ),
                    ),
                    title: Text(l10n.kissVariantHead),
                    trailing: const ExcludeSemantics(
                      child: Icon(Icons.chevron_right_rounded),
                    ),
                    onTap: () {
                      AppHaptics.tap();
                      Navigator.of(sheetContext).pop(KissVariant.head);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (variant == null || !mounted) return;
    }

    _cancelHaptic?.call();
    _cancelHaptic = AppHaptics.confirm();
    setState(() {
      _isSending = true;
      _error = null;
    });

    try {
      final created = await ref.read(interactionsRepositoryProvider).sendInteraction(
            coupleId: couple.id,
            receiverId: receiverId,
            type: type,
            variant: variant,
          );
      ref.invalidate(interactionsProvider);
      if (mounted) setState(() => _sendBurstCount++);
      unawaited(
        ref.read(notificationsRepositoryProvider).dispatchPush(
              'interaction',
              subtype: type.id,
              interactionId: created.id,
              interactionType: type.id,
              variant: variant?.id,
              status: created.status.id,
            ),
      );
    } catch (e, st) {
      ref.reportError(
        'interactions.send',
        e,
        stack: st,
        context: {'event_type': type.id},
      );
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      final isGirl =
          ref.read(currentProfileProvider).valueOrNull?.avatarType ==
              AvatarType.girl;
      setState(
        () => _error = localizedErrorMessage(
          l10n,
          e,
          rateLimitMessage: isGirl
              ? l10n.interactionRateLimitError_girl
              : l10n.interactionRateLimitError,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final userId = ref.watch(currentUserIdProvider);
    ref.watch(currentCoupleProvider);
    final myProfile = ref.watch(currentProfileProvider).valueOrNull;
    final partnerProfile = ref.watch(partnerProfileProvider).valueOrNull;
    final appResumed = ref.watch(appLifecycleResumedProvider);
    final shouldAnimate = MotionPolicy.shouldAnimate(
      context,
      profileReduceMotion: myProfile?.reduceMotion ?? false,
      appResumed: appResumed,
    );
    final interactions = ref.watch(interactionsProvider).valueOrNull ?? const [];

    CoupleInteraction? latestIncoming;
    if (userId != null) {
      for (final item in interactions) {
        if (item.receiverId == userId) {
          latestIncoming = item;
          break;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (latestIncoming != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _IncomingInteractionBanner(
              interaction: latestIncoming,
              partnerName: partnerProfile?.displayName ?? '...',
              partnerIsGirl: partnerProfile?.avatarType == AvatarType.girl,
              viewerIsGirl: myProfile?.avatarType == AvatarType.girl,
              now: widget.now,
              onSendBack: () => _send(latestIncoming!.interactionType),
              onTapDetail: () async {
                final id = latestIncoming!.id;
                if (latestIncoming.viewedAt == null) {
                  try {
                    await ref
                        .read(interactionsRepositoryProvider)
                        .markViewed(id);
                  } catch (_) {}
                }
                if (context.mounted) {
                  context.push('/interaction_detail/$id');
                }
              },
            ),
          ),
        FloatingFeedbackBurst(
          triggerCount: _sendBurstCount,
          animate: shouldAnimate,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (ref.watch(currentProfileProvider).valueOrNull?.avatarType ==
                            AvatarType.girl)
                        ? l10n.interactionsSectionTitle_girl
                        : l10n.interactionsSectionTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: InteractionType.values.map((type) {
                      return HoldToSendRippleChip(
                        icon: interactionIcon(type),
                        label: localizedInteraction(
                          l10n,
                          type,
                          isGirl: myProfile?.avatarType == AvatarType.girl,
                        ),
                        animate: shouldAnimate,
                        enabled: !_isSending,
                        onSend: () => _send(type),
                      );
                    }).toList(),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    InlineErrorBanner(message: _error!),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _IncomingInteractionBanner extends StatelessWidget {
  const _IncomingInteractionBanner({
    required this.interaction,
    required this.partnerName,
    required this.partnerIsGirl,
    required this.viewerIsGirl,
    required this.now,
    required this.onSendBack,
    required this.onTapDetail,
  });

  final CoupleInteraction interaction;
  final String partnerName;
  final bool partnerIsGirl;
  final bool viewerIsGirl;
  final DateTime now;
  final VoidCallback onSendBack;
  final VoidCallback onTapDetail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final label = localizedInteraction(
      l10n,
      interaction.interactionType,
      isGirl: partnerIsGirl,
    );
    final relativeTime = TimestampFormatter.formatAge(
      createdAt: interaction.createdAt,
      nowLabel: l10n.time_now,
      minutesAgo: l10n.time_minutes_ago,
      hoursAgo: l10n.time_hours_ago,
      daysAgo: l10n.time_days_ago,
      now: now,
    );

    return Card(
      child: InkWell(
        onTap: onTapDetail,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.favorite_rounded,
                  color: context.starry.accentOnSurface,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$partnerName · ${(partnerIsGirl ? l10n.interactionsIncomingTitle_girl : l10n.interactionsIncomingTitle)(label)}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      relativeTime,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: onSendBack,
                child: Text(
                  localizedInteractionActionCta(
                    l10n,
                    interaction.interactionType,
                    variant: interaction.variant,
                    viewerIsGirl: viewerIsGirl,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
