import 'package:between_us/core/theme/app_icons.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/activity_ids.dart';
import '../../../core/constants/availability_ids.dart';
import '../../../core/constants/interaction_types.dart';
import '../../../core/constants/mood_ids.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../core/utils/timestamp_formatter.dart';
import '../../../data/models/interaction_model.dart';
import '../../../data/models/message_model.dart';
import '../../../data/models/status_model.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/character_scene_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../providers/interactions_provider.dart';
import '../../../providers/messages_provider.dart';
import '../../../providers/notifications_provider.dart';
import '../../../providers/outfit_color_provider.dart';
import '../../../providers/partner_status_provider.dart';
import '../../../providers/user_status_provider.dart';
import '../../../providers/widget_payload_provider.dart';
import '../../../shared/animations/day_night_ambience.dart';
import '../../../shared/animations/floating_feedback_burst.dart';
import '../../../shared/animations/interaction_moment.dart';
import '../../../shared/animations/interaction_takeover_overlay.dart';
import '../../../shared/animations/motion_policy.dart';
import '../../../shared/animations/sync_magic_connector.dart';
import '../../../shared/utils/app_haptics.dart';
import '../../interactions/presentation/interaction_request_banner.dart';
import '../../interactions/presentation/interaction_request_status_banner.dart';
import '../../../shared/widgets/availability_badge.dart';
import '../../../shared/widgets/fading_horizontal_scroll.dart';
import '../../../shared/widgets/in_app_banner_overlay.dart';
import '../../../shared/widgets/note_speech_bubble.dart';
import '../../../shared/widgets/starry_app_bar.dart';
import '../../../shared/widgets/starry_backdrop.dart';
import '../../characters/data/outfit_recolor_service.dart';
import '../../characters/presentation/character_renderer.dart';
import '../../characters/presentation/outfit_color_sheet.dart';
import '../../interactions/presentation/interactions_section.dart';
import '../../messages/presentation/little_notes_section.dart';
import 'widgets/status_selectors.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

/// One-shot interaction moment for the Character Card (ADR-ENV-15).
///
/// Carries a unique [playOnceId] so the 30s Realtime refetch cannot replay a
/// moment that already finished: as long as the console in
/// `_maybeTriggerTakeover` holds the id, the same row never triggers again.
class _MomentPlan {
  _MomentPlan({
    required this.playOnceId,
    required this.type,
    required this.variant,
    required this.kind,
    this.requesterAvatar,
  });

  final String playOnceId;
  final InteractionType type;
  final KissVariant? variant;
  final MomentKind kind;
  final AvatarType? requesterAvatar;
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Timer? _expirationTicker;
  late final AppLifecycleListener _lifecycleListener;
  DateTime _now = DateTime.now().toUtc();
  final Set<String> _handledTakeoverIds = <String>{};
  final Set<String> _handledResponseIds = <String>{};
  final Set<String> _playedMomentIds = <String>{};
  CoupleInteraction? _activeTakeover;
  _MomentPlan? _activeMoment;
  ({String id, InteractionRequestStatus status})? _activeResponseBanner;
  final _noteBannerDedupe = InAppBannerDeduplicator();
  final _interactionBannerDedupe = InAppBannerDeduplicator();
  final _statusBannerDedupe = InAppBannerDeduplicator();
  final GlobalKey _heroCardKey = GlobalKey();
  int _presetBurstCount = 0;
  bool _wasInSync = false;
  VoidCallback? _cancelHaptic;
  ({String message, IconData icon})? _inAppBanner;
  String? _lastPrewarmedOutfitSig;

  void _ensureHeroCardVisible() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctx = _heroCardKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showInAppBanner(String message, IconData icon) {
    AppHaptics.softImpact();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _inAppBanner = (message: message, icon: icon));
      }
    });
  }

  String _ambienceGreeting(
    AppLocalizations l10n,
    DateTime localNow,
    AvatarType avatarType,
  ) {
    final isGirl = avatarType == AvatarType.girl;
    switch (DayNightAmbience.phaseForHour(localNow.hour)) {
      case DayPhase.morning:
        return isGirl
            ? l10n.ambienceMorningGreeting_girl
            : l10n.ambienceMorningGreeting;
      case DayPhase.afternoon:
        return isGirl
            ? l10n.ambienceAfternoonGreeting_girl
            : l10n.ambienceAfternoonGreeting;
      case DayPhase.sunset:
        return isGirl
            ? l10n.ambienceSunsetGreeting_girl
            : l10n.ambienceSunsetGreeting;
      case DayPhase.night:
        return isGirl
            ? l10n.ambienceNightGreeting_girl
            : l10n.ambienceNightGreeting;
    }
  }

  void _maybeTriggerTakeover(List<CoupleInteraction> interactions) {
    final userId = ref.read(currentUserIdProvider);
    if (userId != null) {
      final cutoff = DateTime.now().toUtc().subtract(const Duration(minutes: 5));
      for (final item in interactions) {
        if (item.senderId == userId &&
            item.status != InteractionRequestStatus.sent &&
            item.respondedAt != null &&
            item.respondedAt!.isAfter(cutoff)) {
          // The moment id keeps the finished animation from replaying when the
          // Realtime subscription refetches the same row.
          final momentId = 'response_${item.id}';
          if (!_handledResponseIds.contains(item.id) &&
              !_playedMomentIds.contains(momentId)) {
            _handledResponseIds.add(item.id);
            _playedMomentIds.add(momentId);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              setState(() {
                _activeResponseBanner = (id: item.id, status: item.status);
                _activeMoment = _MomentPlan(
                  playOnceId: momentId,
                  type: item.interactionType,
                  variant: item.variant,
                  kind: item.status == InteractionRequestStatus.accepted
                      ? MomentKind.accept
                      : MomentKind.reject,
                  requesterAvatar: ref.read(currentProfileProvider).valueOrNull?.avatarType,
                );
              });
              _ensureHeroCardVisible();
            });
          }
          break;
        }
      }
    }

    final takeoverEligible = interactions
        .where(
          (i) =>
              !i.interactionType.isRequestable ||
              i.status == InteractionRequestStatus.accepted,
        )
        .toList();
    final next = TakeoverTracker.pickNextTakeover(
      interactions: takeoverEligible,
      currentUserId: userId,
      handledIds: _handledTakeoverIds,
    );
    if (next == null) return;
    _handledTakeoverIds.add(next.id);
    ref
        .read(interactionsRepositoryProvider)
        .markViewed(next.id)
        .catchError((_) {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _activeTakeover = next);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _expirationTicker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now().toUtc());
      }
    });
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        if (!mounted) return;
        setState(() => _now = DateTime.now().toUtc());
        ref.read(userStatusProvider.notifier).syncFromServerOrFlushPending();
        ref.invalidate(partnerProfileProvider);
        ref.invalidate(partnerStatusProvider);
        ref.invalidate(interactionsProvider);
        final payload = ref.read(widgetPayloadProvider);
        ref.read(homeWidgetServiceProvider).syncPayload(payload).catchError((_) {});
      },
    );
  }

  @override
  void dispose() {
    _cancelHaptic?.call();
    _expirationTicker?.cancel();
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final myProfile = ref.watch(currentProfileProvider).valueOrNull;
    final partnerProfile = ref.watch(partnerProfileProvider).valueOrNull;
    final couple = ref.watch(currentCoupleProvider).valueOrNull;
    final myStatusState = ref.watch(userStatusProvider);
    final partnerStatus = ref.watch(partnerStatusProvider).valueOrNull;
    final appResumed = ref.watch(appLifecycleResumedProvider);
    final shouldAnimate = MotionPolicy.shouldAnimate(
      context,
      profileReduceMotion: myProfile?.reduceMotion ?? false,
      appResumed: appResumed,
    );
    ref.watch(widgetPayloadProvider);
    ref.watch(notificationPrefsProvider);
    final initialInteractions = ref.watch(interactionsProvider).valueOrNull;
    if (initialInteractions != null) {
      _maybeTriggerTakeover(initialInteractions);
    }
    ref.listen<AsyncValue<List<CoupleInteraction>>>(
      interactionsProvider,
      (_, next) {
        final items = next.valueOrNull;
        if (items != null) {
          _maybeTriggerTakeover(items);
          final myId = ref.read(currentUserIdProvider);
          final latestIncoming = items
              .where((i) => myId != null && i.receiverId == myId)
              .firstOrNull;
          if (_interactionBannerDedupe.shouldShowEvent(latestIncoming?.id) &&
              latestIncoming != null &&
              ref.read(notificationPrefsProvider).interactionsEnabled &&
              !TakeoverTracker.isTakeoverType(latestIncoming.interactionType)) {
            final partner = ref.read(partnerProfileProvider).valueOrNull;
            final name = partner?.displayName ?? '...';
            final isPartnerGirl = partner?.avatarType == AvatarType.girl;
            final gestureLabel = localizedInteraction(
              l10n,
              latestIncoming.interactionType,
              isGirl: isPartnerGirl,
            );
            _showInAppBanner(
              '$name · ${(isPartnerGirl ? l10n.interactionsIncomingTitle_girl : l10n.interactionsIncomingTitle)(gestureLabel)}',
              AppIcons.heartFill,
            );
          }
        }
      },
    );
    ref.listen<AsyncValue<List<LittleNote>>>(
      messagesProvider,
      (_, next) {
        final notes = next.valueOrNull;
        if (notes == null) return;
        final myId = ref.read(currentUserIdProvider);
        final latestPartnerNote = notes
            .where((n) => myId != null && n.senderId != myId)
            .firstOrNull;
        if (_noteBannerDedupe.shouldShowEvent(latestPartnerNote?.id) &&
            latestPartnerNote != null &&
            ref.read(notificationPrefsProvider).notesEnabled) {
          final partner = ref.read(partnerProfileProvider).valueOrNull;
          final name = partner?.displayName ?? '...';
          final isPartnerGirl = partner?.avatarType == AvatarType.girl;
          _showInAppBanner(
            isPartnerGirl
                ? l10n.bannerNewNote_girl(name)
                : l10n.bannerNewNote(name),
            AppIcons.editNote,
          );
        }
      },
    );
    ref.listen<AsyncValue<UserStatus?>>(
      partnerStatusProvider,
      (_, next) {
        final status = next.valueOrNull;
        final sig = status == null
            ? null
            : '${status.updatedAt?.toIso8601String()}_${status.activityId.id}_${status.moodId.id}_${status.availabilityId.id}';
        if (_statusBannerDedupe.shouldShowEvent(sig) &&
            status != null &&
            ref.read(notificationPrefsProvider).statusNotificationsEnabled) {
          final partner = ref.read(partnerProfileProvider).valueOrNull;
          final name = partner?.displayName ?? '...';
          final isPartnerGirl = partner?.avatarType == AvatarType.girl;
          _showInAppBanner(
            isPartnerGirl
                ? l10n.bannerStatusUpdated_girl(name)
                : l10n.bannerStatusUpdated(name),
            AppIcons.sparkles,
          );
        }
      },
    );

    final myAvatar = myProfile?.avatarType ?? AvatarType.boy;
    final partnerAvatar = partnerProfile?.avatarType ??
        (myAvatar == AvatarType.boy ? AvatarType.girl : AvatarType.boy);
    final myOutfitColors = ref.watch(myOutfitColorsProvider);
    final partnerOutfitColors = ref.watch(partnerOutfitColorsProvider);
    final boyOutfitColors =
        myAvatar == AvatarType.boy ? myOutfitColors : partnerOutfitColors;
    final girlOutfitColors =
        myAvatar == AvatarType.girl ? myOutfitColors : partnerOutfitColors;
    _lastPrewarmedOutfitSig = OutfitRecolorService.prewarmIfCustom(
      boyOutfit: boyOutfitColors,
      girlOutfit: girlOutfitColors,
      lastSignature: _lastPrewarmedOutfitSig,
    );

    final notes = ref.watch(messagesProvider).valueOrNull ?? const <LittleNote>[];
    final latestNote = notes.isEmpty ? null : notes.first;
    final hasFreshBubble = latestNote != null &&
        _now.difference(latestNote.createdAt.toUtc()).abs() <
            const Duration(hours: 6);
    final myUserId = myProfile?.id ?? ref.watch(currentUserIdProvider);
    final myBubbleText =
        hasFreshBubble && latestNote.senderId == myUserId
            ? latestNote.content
            : null;
    final partnerBubbleText =
        hasFreshBubble && latestNote.senderId != myUserId
            ? latestNote.content
            : null;

    final myStatus = myStatusState.status;
    final myActivity = myStatus?.effectiveActivityAt(_now) ?? ActivityId.relaxing;
    final myMood = myStatus?.moodId ?? MoodId.normal;
    final myAvailability = myStatus?.availabilityId ?? AvailabilityId.available;

    final partnerActivity =
        partnerStatus?.effectiveActivityAt(_now) ?? ActivityId.relaxing;
    final partnerMood = partnerStatus?.moodId ?? MoodId.normal;
    final partnerAvailability =
        partnerStatus?.availabilityId ?? AvailabilityId.available;
    final manifestKeys =
        ref.watch(characterManifestKeysProvider).valueOrNull ?? const <String>{};
    final togetherEnabled = ref.watch(togetherModeEnabledProvider);
    final togetherAsset = (!togetherEnabled || partnerStatus == null)
        ? null
        : CharacterSceneResolver.resolveTogetherAsset(
            myActivity: myActivity,
            partnerActivity: partnerActivity,
            manifestKeys: manifestKeys,
          );
    final inSync = SyncMagicEvaluator.isInSync(
      myStatus: myStatus,
      partnerStatus: partnerStatus,
      now: _now,
    );
    if (inSync && !_wasInSync) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _cancelHaptic?.call();
        _cancelHaptic = AppHaptics.heartbeat();
      });
    }
    _wasInSync = inSync;

    return Stack(
      children: [
        Scaffold(
          extendBodyBehindAppBar: true,
          appBar: StarryAppBar(
            centerTitle: false,
            titleWidget: StarryHomeBrandTitle(title: l10n.appTitle),
            actions: [
              StarryGlassActionCluster(
                children: [
                  if (myProfile != null)
                    IconButton(
                      tooltip: l10n.outfitColorsTitle,
                      icon: const Icon(AppIcons.wardrobe),
                      onPressed: () {
                        AppHaptics.softImpact();
                        showOutfitColorSheet(context, profile: myProfile);
                      },
                    ),
                  IconButton(
                    tooltip: l10n.sweetJarTitle,
                    icon: const Icon(AppIcons.sparkles),
                    onPressed: () {
                      AppHaptics.softImpact();
                      context.push('/sweet_jar');
                    },
                  ),
                  IconButton(
                    tooltip: l10n.settingsTitle,
                    icon: const Icon(AppIcons.settings),
                    onPressed: () {
                      AppHaptics.softImpact();
                      context.push('/settings');
                    },
                  ),
                ],
              ),
            ],
          ),
          body: StarryBackdrop(
            localNow: _now.toLocal(),
            animate: shouldAnimate,
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: () async {
                  setState(() => _now = DateTime.now().toUtc());
                  await ref
                      .read(userStatusProvider.notifier)
                      .syncFromServerOrFlushPending();
                  ref.invalidate(partnerStatusProvider);
                  ref.invalidate(partnerProfileProvider);
                  ref.invalidate(interactionsProvider);
                  ref.invalidate(messagesProvider);
                },
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Icon(
                            ambienceGreetingIcon(_now.toLocal()),
                            size: 18,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _ambienceGreeting(l10n, _now.toLocal(), myAvatar),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: scheme.onSurface,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                if (myStatusState.isOffline || myStatusState.hasPendingSync)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: Card(
                        color: context.starry.glassSurfaceStrong,
                        child: ListTile(
                          minVerticalPadding: AppSpacing.s8,
                          leading: ExcludeSemantics(
                            child: Icon(
                              AppIcons.cloudOff,
                              color: context.starry.accentOnSurface,
                            ),
                          ),
                          title: Text(
                            myStatusState.hasPendingSync
                                ? l10n.statusOfflinePending
                                : l10n.error_offline,
                            style: TextStyle(
                              color: context.starry.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Card(
                  key: _heroCardKey,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 12,
                    ),
                    child: Column(
                      children: [
                        if (_activeMoment != null)
                          InteractionMomentStage(
                            key: ValueKey(_activeMoment!.playOnceId),
                            type: _activeMoment!.type,
                            variant: _activeMoment!.variant,
                            kind: _activeMoment!.kind,
                            animate: shouldAnimate,
                            playOnceId: _activeMoment!.playOnceId,
                            skipLabel: l10n.button_skip,
                            boyOutfit: boyOutfitColors,
                            girlOutfit: girlOutfitColors,
                            drawnSceneAsset: () {
                              final gesture =
                                  CharacterSceneResolver.gestureNameForMoment(
                                type: _activeMoment!.type,
                                variant: _activeMoment!.variant,
                                isReject:
                                    _activeMoment!.kind == MomentKind.reject,
                                requesterAvatar:
                                    _activeMoment!.requesterAvatar,
                              );
                              if (gesture == null) return null;
                              return CharacterSceneResolver
                                  .resolveGestureAssetFromManifestKeys(
                                gesture: gesture,
                                manifestKeys: manifestKeys,
                              );
                            }(),
                            boy: ExcludeSemantics(
                              child: CharacterRenderer(
                                key: const ValueKey('moment_boy'),
                                avatarType: myProfile?.avatarType ??
                                    AvatarType.boy,
                                activity: myActivity,
                                mood: myMood,
                                size: 116,
                                animate: shouldAnimate,
                                outfitColors: myOutfitColors,
                              ),
                            ),
                            girl: ExcludeSemantics(
                              child: CharacterRenderer(
                                key: const ValueKey('moment_girl'),
                                avatarType: partnerProfile?.avatarType ??
                                    (myProfile?.avatarType == AvatarType.boy
                                        ? AvatarType.girl
                                        : AvatarType.boy),
                                activity: partnerActivity,
                                mood: partnerMood,
                                size: 116,
                                animate: shouldAnimate,
                                outfitColors: partnerOutfitColors,
                              ),
                            ),
                            onCompleted: () {
                              if (mounted) {
                                setState(() => _activeMoment = null);
                              }
                            },
                          )
                        else if (togetherAsset != null) ...[
                          ExcludeSemantics(
                            child: TogetherCharacterRenderer(
                              activity: myActivity,
                              size: 136,
                              animate: shouldAnimate,
                              boyOutfit: boyOutfitColors,
                              girlOutfit: girlOutfitColors,
                            ),
                          ),
                          if (inSync) ...[
                            const SizedBox(height: 8),
                            SyncMagicConnector(
                              inSync: true,
                              animate: shouldAnimate,
                              horizontal: false,
                              syncLabel: l10n.syncMagicLabel,
                            ),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _PartnerCompactSummary(
                                  name: myProfile?.displayName ?? '...',
                                  activityLabel: localizedActivity(
                                    l10n,
                                    myActivity,
                                    avatarType: myAvatar,
                                  ),
                                  moodLabel: localizedMood(
                                    l10n,
                                    myMood,
                                    avatarType: myAvatar,
                                  ),
                                  availability: myAvailability,
                                  availabilityLabel: localizedAvailability(
                                    l10n,
                                    myAvailability,
                                    avatarType: myAvatar,
                                  ),
                                  updatedAt: myStatus?.updatedAt,
                                  now: _now,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _PartnerCompactSummary(
                                  name: partnerProfile?.displayName ?? '...',
                                  activityLabel: localizedActivity(
                                    l10n,
                                    partnerActivity,
                                    avatarType: partnerAvatar,
                                  ),
                                  moodLabel: localizedMood(
                                    l10n,
                                    partnerMood,
                                    avatarType: partnerAvatar,
                                  ),
                                  availability: partnerAvailability,
                                  availabilityLabel: localizedAvailability(
                                    l10n,
                                    partnerAvailability,
                                    avatarType: partnerAvatar,
                                  ),
                                  updatedAt: partnerStatus?.updatedAt,
                                  now: _now,
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          if (myBubbleText != null ||
                              partnerBubbleText != null) ...[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Center(
                                    child: myBubbleText != null
                                        ? NoteSpeechBubble(
                                            text: myBubbleText,
                                            animate: shouldAnimate,
                                            isPartner: false,
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ),
                                const SizedBox(width: 48),
                                Expanded(
                                  child: Center(
                                    child: partnerBubbleText != null
                                        ? NoteSpeechBubble(
                                            text: partnerBubbleText,
                                            animate: shouldAnimate,
                                            isPartner: true,
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                          ],
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _CharacterStatusColumn(
                                  name: myProfile?.displayName ?? '...',
                                  avatarType: myAvatar,
                                  activity: myActivity,
                                  mood: myMood,
                                  availability: myAvailability,
                                  activityLabel: localizedActivity(
                                    l10n,
                                    myActivity,
                                    avatarType: myAvatar,
                                  ),
                                  moodLabel: localizedMood(
                                    l10n,
                                    myMood,
                                    avatarType: myAvatar,
                                  ),
                                  availabilityLabel: localizedAvailability(
                                    l10n,
                                    myAvailability,
                                    avatarType: myAvatar,
                                  ),
                                  updatedAt: myStatus?.updatedAt,
                                  now: _now,
                                  animate: shouldAnimate,
                                  outfitColors: myOutfitColors,
                                  onCharacterTap: myProfile == null
                                      ? null
                                      : () => showOutfitColorSheet(
                                            context,
                                            profile: myProfile,
                                          ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(top: 40),
                                child: SyncMagicConnector(
                                  inSync: inSync,
                                  animate: shouldAnimate,
                                  horizontal: true,
                                ),
                              ),
                              Expanded(
                                child: _CharacterStatusColumn(
                                  name: partnerProfile?.displayName ?? '...',
                                  avatarType: partnerAvatar,
                                  activity: partnerActivity,
                                  mood: partnerMood,
                                  availability: partnerAvailability,
                                  activityLabel: partnerStatus == null
                                      ? (partnerAvatar == AvatarType.girl
                                          ? l10n.statusPartnerEmpty_girl
                                          : l10n.statusPartnerEmpty)
                                      : localizedActivity(
                                          l10n,
                                          partnerActivity,
                                          avatarType: partnerAvatar,
                                        ),
                                  moodLabel: partnerStatus == null
                                      ? ''
                                      : localizedMood(
                                          l10n,
                                          partnerMood,
                                          avatarType: partnerAvatar,
                                        ),
                                  availabilityLabel: localizedAvailability(
                                    l10n,
                                    partnerAvailability,
                                    avatarType: partnerAvatar,
                                  ),
                                  updatedAt: partnerStatus?.updatedAt,
                                  now: _now,
                                  animate: shouldAnimate,
                                  outfitColors: partnerOutfitColors,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (togetherAsset == null && inSync) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s12,
                              vertical: AppSpacing.s8,
                            ),
                            decoration: BoxDecoration(
                              color: context.starry.pillSurface,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              border: Border.all(
                                color: context.starry.glassBorder,
                              ),
                            ),
                            child: Text(
                              l10n.syncMagicLabel,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: context.starry.accentOnSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                        if (_activeMoment != null || partnerProfile == null) ...[
                          const SizedBox(height: 12),
                          Text(
                            partnerProfile != null
                                ? l10n.homePairedWith(partnerProfile.displayName)
                                : (couple?.isPaired == true
                                    ? l10n.homeDay1Title
                                    : (myAvatar == AvatarType.girl
                                        ? l10n.homeWaitingPartnerCard_girl
                                        : l10n.homeWaitingPartnerCard)),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (ref.watch(pendingIncomingRequestProvider) case final req?) ...[
                  InteractionRequestBanner(
                    request: req,
                    senderIsGirl: partnerAvatar == AvatarType.girl,
                    onResponded: (status) {
                      if (!mounted) return;
                      _cancelHaptic?.call();
                      _cancelHaptic = status == InteractionRequestStatus.accepted
                          ? AppHaptics.heartbeat()
                          : AppHaptics.gentleDecline();
                      final momentId = 'local_${req.id}';
                      if (_playedMomentIds.contains(momentId)) return;
                      _playedMomentIds.add(momentId);
                      setState(() {
                        _activeMoment = _MomentPlan(
                          playOnceId: momentId,
                          type: req.interactionType,
                          variant: req.variant,
                          kind: status == InteractionRequestStatus.accepted
                              ? MomentKind.accept
                              : MomentKind.reject,
                          requesterAvatar: partnerAvatar,
                        );
                      });
                      _ensureHeroCardVisible();
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                if (_activeResponseBanner case final resp?) ...[
                  InteractionRequestStatusBanner(
                    partnerName: partnerProfile?.displayName ?? '',
                    partnerAvatarType: partnerAvatar,
                    status: resp.status,
                    onDismiss: () =>
                        setState(() => _activeResponseBanner = null),
                  ),
                  const SizedBox(height: 12),
                ],
                FloatingFeedbackBurst(
                  triggerCount: _presetBurstCount,
                  animate: shouldAnimate,
                  child: QuickPresetsBar(
                    activeActivity: myActivity,
                    activeMood: myMood,
                    activeAvailability: myAvailability,
                    avatarType: myAvatar,
                    onSelectPreset: (preset) {
                      AppHaptics.softImpact();
                      setState(() => _presetBurstCount++);
                      ref.read(userStatusProvider.notifier).applyPreset(preset);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.statusMySectionTitle,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        DimensionChipSelector<ActivityId>(
                          title: myAvatar == AvatarType.girl
                              ? l10n.statusActivityTitle_girl
                              : l10n.statusActivityTitle,
                          items: ActivityId.forAvatar(myAvatar),
                          selectedItem: myActivity,
                          labelBuilder: (item) => localizedActivity(
                            l10n,
                            item,
                            avatarType: myAvatar,
                          ),
                          onSelected: (activity) {
                            AppHaptics.softImpact();
                            ref
                                .read(userStatusProvider.notifier)
                                .updateActivity(activity);
                          },
                        ),
                        const SizedBox(height: 16),
                        DimensionChipSelector<MoodId>(
                          title: l10n.statusMoodTitle,
                          items: MoodId.values,
                          selectedItem: myMood,
                          labelBuilder: (item) => localizedMood(
                            l10n,
                            item,
                            avatarType: myAvatar,
                          ),
                          onSelected: (mood) {
                            AppHaptics.softImpact();
                            ref.read(userStatusProvider.notifier).updateMood(mood);
                          },
                        ),
                        const SizedBox(height: 16),
                        AvailabilityGridSelector(
                          title: myAvatar == AvatarType.girl
                              ? l10n.statusAvailabilityTitle_girl
                              : l10n.statusAvailabilityTitle,
                          selectedItem: myAvailability,
                          labelBuilder: (item) => localizedAvailability(
                            l10n,
                            item,
                            avatarType: myAvatar,
                          ),
                          onSelected: (availability) {
                            AppHaptics.softImpact();
                            ref
                                .read(userStatusProvider.notifier)
                                .updateAvailability(availability);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                InteractionsSection(now: _now),
                const SizedBox(height: 16),
                LittleNotesSection(now: _now),
              ],
            ),
          ),
        ),
      ),
        ),
        if (_activeTakeover != null)
          InteractionTakeoverOverlay(
            key: ValueKey('takeover_${_activeTakeover!.id}'),
            interaction: _activeTakeover!,
            message: () {
              final senderIsGirl = partnerAvatar == AvatarType.girl;
              final takeoverGesture = localizedInteraction(
                l10n,
                _activeTakeover!.interactionType,
                isGirl: senderIsGirl,
              );
              final senderName = partnerProfile?.displayName ?? '...';
              return senderIsGirl
                  ? l10n.takeoverReceivedBanner_girl(senderName, takeoverGesture)
                  : l10n.takeoverReceivedBanner(senderName, takeoverGesture);
            }(),
            animate: shouldAnimate,
            onDismiss: () {
              if (mounted) {
                setState(() => _activeTakeover = null);
              }
            },
          ),
        if (_inAppBanner != null)
          InAppBannerOverlay(
            key: ValueKey('banner_${_inAppBanner!.message}'),
            message: _inAppBanner!.message,
            icon: _inAppBanner!.icon,
            onDismiss: () {
              if (mounted) {
                setState(() => _inAppBanner = null);
              }
            },
          ),
      ],
    );
  }
}

class _CharacterStatusColumn extends StatelessWidget {
  const _CharacterStatusColumn({
    required this.name,
    required this.avatarType,
    required this.activity,
    required this.mood,
    required this.availability,
    required this.activityLabel,
    required this.moodLabel,
    required this.availabilityLabel,
    required this.updatedAt,
    required this.now,
    this.animate = false,
    this.outfitColors = const OutfitColorSet(),
    this.onCharacterTap,
  });

  final String name;
  final AvatarType avatarType;
  final ActivityId activity;
  final MoodId mood;
  final AvailabilityId availability;
  final String activityLabel;
  final String moodLabel;
  final String availabilityLabel;
  final DateTime? updatedAt;
  final DateTime now;
  final bool animate;
  final OutfitColorSet outfitColors;
  final VoidCallback? onCharacterTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ExcludeSemantics(
          child: CharacterRenderer(
            avatarType: avatarType,
            activity: activity,
            mood: mood,
            size: 92,
            animate: animate,
            outfitColors: outfitColors,
            onTap: onCharacterTap,
          ),
        ),
        const SizedBox(height: 8),
        _PartnerCompactSummary(
          name: name,
          activityLabel: activityLabel,
          moodLabel: moodLabel,
          availability: availability,
          availabilityLabel: availabilityLabel,
          updatedAt: updatedAt,
          now: now,
        ),
      ],
    );
  }
}

class _PartnerCompactSummary extends StatelessWidget {
  const _PartnerCompactSummary({
    required this.name,
    required this.activityLabel,
    required this.moodLabel,
    required this.availability,
    required this.availabilityLabel,
    required this.updatedAt,
    required this.now,
  });

  final String name;
  final String activityLabel;
  final String moodLabel;
  final AvailabilityId availability;
  final String availabilityLabel;
  final DateTime? updatedAt;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final stale = TimestampFormatter.isStale(updatedAt, now: now);
    final relativeTime = updatedAt == null
        ? null
        : TimestampFormatter.formatRelative(
            updatedAt: updatedAt,
            nowLabel: l10n.time_now,
            minutesAgo: l10n.time_minutes_ago,
            hoursAgo: l10n.time_hours_ago,
            staleLabel: l10n.time_stale_indicator,
            now: now,
          );

    return Column(
      children: [
        Text(
          name,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 8),
        AvailabilityBadge(
          availability: availability,
          label: availabilityLabel,
          compact: true,
        ),
        const SizedBox(height: 8),
        Text(
          moodLabel.isEmpty ? activityLabel : '$activityLabel · $moodLabel',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (relativeTime != null) ...[
          const SizedBox(height: 8),
          Text(
            relativeTime,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant
                      .withValues(alpha: stale ? 0.78 : 0.95),
                ),
          ),
        ],
      ],
    );
  }
}
