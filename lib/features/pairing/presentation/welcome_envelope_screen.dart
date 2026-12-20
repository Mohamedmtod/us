import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/activity_ids.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../core/theme/theme.dart';
import '../../../data/models/couple_model.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../providers/outfit_color_provider.dart';
import '../../../shared/animations/celebration_burst.dart';
import '../../../shared/animations/motion_policy.dart';
import '../../../shared/utils/app_haptics.dart';
import '../../../shared/widgets/starry_app_bar.dart';
import '../../../shared/widgets/starry_backdrop.dart';
import '../../../shared/widgets/wax_seal_envelope.dart';
import '../../characters/presentation/character_renderer.dart';

/// Pure logic helper deciding if First-Open Surprise should trigger automatically.
bool shouldShowFirstOpenEnvelope({
  required Couple? couple,
  required String? currentUserId,
}) {
  if (couple == null || currentUserId == null) return false;
  return couple.memberTwo == currentUserId &&
      couple.memberTwoWelcomeSeenAt == null;
}

/// Resolves the welcome envelope copy with the locked warm fallback.
///
/// When the stored seed is empty or equals the unlocalized `"Welcome"`
/// placeholder in an Arabic locale, returns [fallbackDefault].
String resolveWelcomeEnvelopeText(String? rawMessage, String fallbackDefault) {
  final trimmed = rawMessage?.trim() ?? '';
  if (trimmed.isEmpty || trimmed.toLowerCase() == 'welcome') {
    return fallbackDefault;
  }
  return trimmed;
}

class WelcomeEnvelopeScreen extends ConsumerStatefulWidget {
  const WelcomeEnvelopeScreen({
    super.key,
    this.isReplay = false,
  });

  final bool isReplay;

  @override
  ConsumerState<WelcomeEnvelopeScreen> createState() =>
      _WelcomeEnvelopeScreenState();
}

class _WelcomeEnvelopeScreenState extends ConsumerState<WelcomeEnvelopeScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _pulseController;
  bool _opened = false;
  bool _marking = false;
  VoidCallback? _cancelHaptic;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
  }

  @override
  void dispose() {
    _cancelHaptic?.call();
    _controller.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _syncPulse(bool shouldAnimate) {
    if (!_opened && shouldAnimate) {
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else if (_pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.value = 0.0;
    }
  }

  Future<void> _openEnvelope(Couple? couple) async {
    if (_opened) return;
    _cancelHaptic?.call();
    _cancelHaptic = AppHaptics.heartbeat();
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    if (disableAnimations) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
    }
    setState(() => _opened = true);

    // Replay from Settings NEVER overwrites member_two_welcome_seen_at.
    if (!widget.isReplay &&
        couple != null &&
        couple.memberTwoWelcomeSeenAt == null &&
        !_marking) {
      _marking = true;
      try {
        await ref.read(coupleRepositoryProvider).markWelcomeSeen(couple.id);
        ref.invalidate(currentCoupleProvider);
      } catch (_) {
        // Non-blocking: user can still enter Home even on flaky network
      } finally {
        _marking = false;
      }
    }
  }

  void _finish() {
    if (widget.isReplay && context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final couple = ref.watch(currentCoupleProvider).valueOrNull;
    final myOutfit = ref.watch(myOutfitColorsProvider);
    final partnerOutfit = ref.watch(partnerOutfitColorsProvider);
    final isGirl =
        ref.watch(currentProfileProvider).valueOrNull?.avatarType ==
            AvatarType.girl;
    final boyOutfitColors = isGirl ? partnerOutfit : myOutfit;
    final girlOutfitColors = isGirl ? myOutfit : partnerOutfit;
    final shouldAnimate = MotionPolicy.shouldAnimate(
      context,
      profileReduceMotion:
          ref.watch(currentProfileProvider).valueOrNull?.reduceMotion ?? false,
      appResumed: ref.watch(appLifecycleResumedProvider),
    );
    _syncPulse(shouldAnimate);
    final tokens = context.starry;
    final titleText =
        isGirl ? l10n.welcomeEnvelopeTitle_girl : l10n.welcomeEnvelopeTitle;
    final messageText = resolveWelcomeEnvelopeText(
      couple?.welcomeMessage,
      l10n.welcomeEnvelopeDefaultMessage,
    );
    final signatureText = isGirl
        ? l10n.welcomeEnvelopeSignature_girl
        : l10n.welcomeEnvelopeSignature;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: widget.isReplay ? StarryAppBar(title: titleText) : null,
      body: StarryBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!widget.isReplay) ...[
                      Text(
                        titleText,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                    ],
                    ExcludeSemantics(
                      child: Center(
                        child: TogetherCharacterRenderer(
                          activity: ActivityId.relaxing,
                          explicitAsset:
                              'assets/characters/rendered/together_im_here.png',
                          size: 140,
                          animate: false,
                          boyOutfit: boyOutfitColors,
                          girlOutfit: girlOutfitColors,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AnimatedBuilder(
                      animation: Listenable.merge([_controller, _pulseController]),
                      builder: (context, _) {
                        final openCurve = Curves.easeOutCubic.transform(_controller.value);
                        final pulse = shouldAnimate ? _pulseController.value : 0.0;
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            if (_opened && shouldAnimate)
                              CelebrationBurst(
                                animate: shouldAnimate,
                                playOnceId:
                                    'welcome_envelope_${couple?.id ?? "local"}',
                                size: 220,
                              ),
                            if (!_opened)
                              InkWell(
                                onTap: () => _openEnvelope(couple),
                                borderRadius: BorderRadius.circular(AppRadius.control),
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.s16),
                                  child: Column(
                                    key: const ValueKey('sealed'),
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      WaxSealEnvelope(
                                        tokens: tokens,
                                        openProgress: openCurve,
                                        pulseValue: pulse,
                                        width: 224,
                                        height: 148,
                                      ),
                                      const SizedBox(height: AppSpacing.s16),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.s16,
                                          vertical: AppSpacing.s8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: tokens.glassSurface,
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.pill,
                                          ),
                                          border: Border.all(
                                            color: tokens.glassBorder,
                                          ),
                                        ),
                                        child: Text(
                                          isGirl
                                              ? l10n.welcomeEnvelopeTapToOpen_girl
                                              : l10n.welcomeEnvelopeTapToOpen,
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              Column(
                                key: const ValueKey('opened'),
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  WaxSealEnvelope(
                                    tokens: tokens,
                                    openProgress: openCurve,
                                    pulseValue: 0.0,
                                    width: 148,
                                    height: 96,
                                  ),
                                  const SizedBox(height: AppSpacing.s12),
                                  Transform.translate(
                                    offset: Offset(0, (1.0 - openCurve) * 20.0),
                                    child: Opacity(
                                      opacity: openCurve.clamp(0.0, 1.0),
                                      child: Card(
                                        child: Padding(
                                          padding: const EdgeInsets.all(
                                            AppSpacing.s24,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Center(
                                                child: Icon(
                                                  AppIcons.heartFill,
                                                  size: 28,
                                                  color: tokens.accentOnSurface,
                                                ),
                                              ),
                                              const SizedBox(
                                                height: AppSpacing.s12,
                                              ),
                                              const Divider(height: 1),
                                              const SizedBox(
                                                height: AppSpacing.s16,
                                              ),
                                              Text(
                                                messageText,
                                                textAlign: TextAlign.center,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleLarge
                                                    ?.copyWith(
                                                      fontFamily: AppTheme
                                                          .cuteArabicFontFamily,
                                                      height: 1.65,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                              const SizedBox(
                                                height: AppSpacing.s16,
                                              ),
                                              Text(
                                                signatureText,
                                                textAlign: TextAlign.end,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall
                                                    ?.copyWith(
                                                      fontFamily: AppTheme
                                                          .cuteArabicFontFamily,
                                                      color: tokens
                                                          .accentOnSurface,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    if (_opened)
                      FilledButton(
                        onPressed: _finish,
                        child: Text(l10n.welcomeEnvelopeEnterSpace),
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
