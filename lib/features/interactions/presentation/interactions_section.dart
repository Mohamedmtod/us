import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../../shared/animations/hold_to_send_ripple.dart';
import '../../../shared/animations/motion_policy.dart';
import '../../../shared/widgets/inline_error_banner.dart';

String localizedInteraction(AppLocalizations l10n, InteractionType type) {
  switch (type) {
    case InteractionType.hug:
      return '${l10n.interaction_hug} 🫂';
    case InteractionType.kiss:
      return '${l10n.interaction_kiss} 💋';
    case InteractionType.cheerUp:
      return '${l10n.interaction_cheer_up} ✨';
    case InteractionType.imHere:
      return '${l10n.interaction_im_here} 🤍';
    case InteractionType.thinkingOfYou:
      return '${l10n.interaction_thinking_of_you} 💭';
    case InteractionType.goodNight:
      return '${l10n.interaction_good_night} 🌙';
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
  String? _error;

  Future<void> _send(InteractionType type) async {
    final userId = ref.read(currentUserIdProvider);
    final couple = ref.read(currentCoupleProvider).valueOrNull;
    if (userId == null || couple == null || !couple.isPaired) return;
    final receiverId = couple.partnerIdFor(userId);
    if (receiverId == null) return;

    KissVariant? variant;
    if (type == InteractionType.kiss) {
      final l10n = AppLocalizations.of(context)!;
      variant = await showModalBottomSheet<KissVariant>(
        context: context,
        builder: (sheetContext) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                minTileHeight: 48,
                title: Text(l10n.kissVariantCheek),
                onTap: () => Navigator.of(sheetContext).pop(KissVariant.cheek),
              ),
              ListTile(
                minTileHeight: 48,
                title: Text(l10n.kissVariantHead),
                onTap: () => Navigator.of(sheetContext).pop(KissVariant.head),
              ),
            ],
          ),
        ),
      );
      if (variant == null || !mounted) return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _isSending = true;
      _error = null;
    });

    try {
      await ref.read(interactionsRepositoryProvider).sendInteraction(
            coupleId: couple.id,
            receiverId: receiverId,
            type: type,
            variant: variant,
          );
      ref.invalidate(interactionsProvider);
      ref.read(notificationsRepositoryProvider).dispatchPush('interaction');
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
        Card(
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
                      label: localizedInteraction(l10n, type),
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
      ],
    );
  }
}

class _IncomingInteractionBanner extends StatelessWidget {
  const _IncomingInteractionBanner({
    required this.interaction,
    required this.partnerName,
    required this.now,
    required this.onSendBack,
    required this.onTapDetail,
  });

  final CoupleInteraction interaction;
  final String partnerName;
  final DateTime now;
  final VoidCallback onSendBack;
  final VoidCallback onTapDetail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final label = localizedInteraction(l10n, interaction.interactionType);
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
                      '$partnerName · ${l10n.interactionsIncomingTitle(label)}',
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
                child: Text('${l10n.button_reply_back} 🤍'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
