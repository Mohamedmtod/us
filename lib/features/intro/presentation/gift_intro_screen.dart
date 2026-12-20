import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../core/theme/theme.dart';
import '../../../providers/auth_provider.dart';
import '../../../shared/animations/motion_policy.dart';
import '../../../shared/utils/app_haptics.dart';
import '../../../shared/widgets/starry_backdrop.dart';
import '../../../shared/widgets/wax_seal_envelope.dart';

/// Persistence helper tracking whether the gift intro has already been shown.
class GiftIntroPrefs {
  GiftIntroPrefs._();

  static const String prefsKey = 'between_us_gift_intro_seen';

  static Future<bool> hasSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(prefsKey) ?? false;
    } catch (_) {
      return true;
    }
  }

  static Future<void> markSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(prefsKey, true);
    } catch (_) {
      // Best-effort persistence.
    }
  }
}

/// Three-step handmade gift introduction tailored for Tasbeeh's first open.
class GiftIntroScreen extends ConsumerStatefulWidget {
  const GiftIntroScreen({
    super.key,
    this.isReplay = false,
  });

  final bool isReplay;

  @override
  ConsumerState<GiftIntroScreen> createState() => _GiftIntroScreenState();
}

class _GiftIntroScreenState extends ConsumerState<GiftIntroScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _breathController;
  int _page = 0;
  VoidCallback? _cancelHaptic;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
  }

  @override
  void dispose() {
    _cancelHaptic?.call();
    _pageController.dispose();
    _breathController.dispose();
    super.dispose();
  }

  void _syncBreathing(bool shouldAnimate) {
    if (shouldAnimate) {
      if (!_breathController.isAnimating) {
        _breathController.repeat();
      }
    } else if (_breathController.isAnimating) {
      _breathController.stop();
      _breathController.value = 0.0;
    }
  }

  Future<void> _goToPage(int target) async {
    AppHaptics.softImpact();
    await _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finish() async {
    _cancelHaptic?.call();
    _cancelHaptic = AppHaptics.heartbeat();
    if (widget.isReplay && context.canPop()) {
      context.pop();
      return;
    }
    await GiftIntroPrefs.markSeen();
    if (!mounted) return;
    context.go('/auth/login');
  }

  Future<void> _handleSkipOrClose() async {
    if (widget.isReplay && context.canPop()) {
      context.pop();
      return;
    }
    await GiftIntroPrefs.markSeen();
    if (!mounted) return;
    context.go('/auth/login');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.starry;
    final shouldAnimate = MotionPolicy.shouldAnimate(
      context,
      profileReduceMotion:
          ref.watch(currentProfileProvider).valueOrNull?.reduceMotion ?? false,
      appResumed: ref.watch(appLifecycleResumedProvider),
    );
    _syncBreathing(shouldAnimate);

    final ctaLabel = switch (_page) {
      0 => l10n.giftIntroPage1Cta,
      1 => l10n.giftIntroPage2Cta,
      _ => l10n.giftIntroPage3Cta,
    };

    return Scaffold(
      body: StarryBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.s16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 3; i++) ...[
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            width: _page == i ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _page == i
                                  ? tokens.accent
                                  : tokens.controlBorder.withValues(alpha: 0.45),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                          ),
                          if (i < 2) const SizedBox(width: AppSpacing.s8),
                        ],
                      ],
                    ),
                    if (widget.isReplay)
                      IconButton(
                        tooltip: l10n.giftIntroSkip,
                        onPressed: _handleSkipOrClose,
                        icon: Icon(
                          AppIcons.close,
                          color: tokens.textSecondary,
                        ),
                      )
                    else if (_page < 2)
                      TextButton(
                        onPressed: _handleSkipOrClose,
                        child: Text(
                          l10n.giftIntroSkip,
                          style: TextStyle(color: tokens.textSecondary),
                        ),
                      )
                    else
                      const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) => setState(() => _page = index),
                  children: [
                    _IntroPageShell(
                      child: AnimatedBuilder(
                        animation: _breathController,
                        builder: (context, child) {
                          final wave = shouldAnimate
                              ? math.sin(_breathController.value * 2 * math.pi)
                              : 0.0;
                          return _DedicationPage(
                            tokens: tokens,
                            l10n: l10n,
                            floatOffset: wave * 4.0,
                            pulseValue: (wave + 1.0) / 2.0,
                          );
                        },
                      ),
                    ),
                    _IntroPageShell(
                      child: _OurWorldPage(
                        tokens: tokens,
                        l10n: l10n,
                      ),
                    ),
                    _IntroPageShell(
                      child: AnimatedBuilder(
                        animation: _breathController,
                        builder: (context, child) {
                          final wave = shouldAnimate
                              ? math.sin(_breathController.value * 2 * math.pi)
                              : 0.0;
                          return _UnwrapGiftPage(
                            tokens: tokens,
                            l10n: l10n,
                            pulseValue: (wave + 1.0) / 2.0,
                            onTapEnvelope: _finish,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s24,
                  AppSpacing.s8,
                  AppSpacing.s24,
                  AppSpacing.s24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        if (_page < 2) {
                          _goToPage(_page + 1);
                        } else {
                          _finish();
                        }
                      },
                      child: Text(ctaLabel),
                    ),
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

class _IntroPageShell extends StatelessWidget {
  const _IntroPageShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: child,
        ),
      ),
    );
  }
}

class _DedicationPage extends StatelessWidget {
  const _DedicationPage({
    required this.tokens,
    required this.l10n,
    required this.floatOffset,
    required this.pulseValue,
  });

  final StarryTokens tokens;
  final AppLocalizations l10n;
  final double floatOffset;
  final double pulseValue;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.translate(
          offset: Offset(0, floatOffset),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 192,
                height: 192,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      tokens.glow.withValues(alpha: 0.28 + 0.14 * pulseValue),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              Image.asset(
                'assets/characters/rendered/together_im_here.png',
                width: 176,
                height: 176,
                fit: BoxFit.contain,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s8,
          ),
          decoration: BoxDecoration(
            color: tokens.glassSurface,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: tokens.glassBorder),
          ),
          child: Text(
            l10n.giftIntroFromTo,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: AppTheme.cuteArabicFontFamily,
                  color: tokens.accentOnSurface,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        const SizedBox(height: AppSpacing.s16),
        Text(
          l10n.giftIntroPage1Title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontFamily: AppTheme.cuteArabicFontFamily,
                color: tokens.textPrimary,
                fontWeight: FontWeight.bold,
                height: 1.35,
              ),
        ),
        const SizedBox(height: AppSpacing.s12),
        Text(
          l10n.giftIntroPage1Body,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: tokens.textSecondary,
                height: 1.65,
              ),
        ),
      ],
    );
  }
}

class _OurWorldPage extends StatelessWidget {
  const _OurWorldPage({
    required this.tokens,
    required this.l10n,
  });

  final StarryTokens tokens;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final highlights = [
      (icon: AppIcons.heartFill, text: l10n.giftIntroPage2Line1),
      (icon: AppIcons.careHeart, text: l10n.giftIntroPage2Line2),
      (icon: AppIcons.sweetJar, text: l10n.giftIntroPage2Line3),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 172,
              height: 172,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    tokens.glow.withValues(alpha: 0.28),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Image.asset(
              'assets/characters/rendered/together_studying.png',
              width: 156,
              height: 156,
              fit: BoxFit.contain,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        Text(
          l10n.giftIntroPage2Title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontFamily: AppTheme.cuteArabicFontFamily,
                color: tokens.textPrimary,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: AppSpacing.s16),
        for (var i = 0; i < highlights.length; i++) ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.s12),
            decoration: BoxDecoration(
              color: tokens.glassSurface,
              borderRadius: BorderRadius.circular(AppRadius.control),
              border: Border.all(color: tokens.glassBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: tokens.pillSurface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    highlights[i].icon,
                    size: 18,
                    color: tokens.accentOnSurface,
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Text(
                    highlights[i].text,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: tokens.textPrimary,
                          height: 1.45,
                        ),
                  ),
                ),
              ],
            ),
          ),
          if (i < highlights.length - 1) const SizedBox(height: AppSpacing.s12),
        ],
      ],
    );
  }
}

class _UnwrapGiftPage extends StatelessWidget {
  const _UnwrapGiftPage({
    required this.tokens,
    required this.l10n,
    required this.pulseValue,
    required this.onTapEnvelope,
  });

  final StarryTokens tokens;
  final AppLocalizations l10n;
  final double pulseValue;
  final VoidCallback onTapEnvelope;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: l10n.giftIntroPage3Cta,
          child: GestureDetector(
            onTap: onTapEnvelope,
            child: WaxSealEnvelope(
              tokens: tokens,
              openProgress: 0.0,
              pulseValue: pulseValue,
              width: 224,
              height: 148,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s24),
        Text(
          l10n.giftIntroPage3Title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontFamily: AppTheme.cuteArabicFontFamily,
                color: tokens.textPrimary,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: AppSpacing.s12),
        Text(
          l10n.giftIntroPage3Body,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: tokens.textSecondary,
                height: 1.65,
              ),
        ),
      ],
    );
  }
}
