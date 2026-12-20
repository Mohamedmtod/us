import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../providers/diagnostics_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../shared/widgets/starry_backdrop.dart';
import '../../intro/presentation/gift_intro_screen.dart';
import '../../pairing/presentation/welcome_envelope_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const Duration _loadTimeout = Duration(seconds: 8);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _routeUser());
  }

  Future<void> _routeUser() async {
    final user = ref.read(authProvider);
    if (!mounted) return;
    if (user == null) {
      final seenIntro = await GiftIntroPrefs.hasSeen();
      if (!mounted) return;
      context.go(seenIntro ? '/auth/login' : '/intro');
      return;
    }

    try {
      final profile = await ref
          .read(currentProfileProvider.future)
          .timeout(_loadTimeout);
      if (!mounted) return;
      if (profile == null) {
        context.go('/onboarding/display_name');
        return;
      }

      final couple =
          await ref.read(currentCoupleProvider.future).timeout(_loadTimeout);
      if (!mounted) return;
      if (couple == null || !couple.isPaired) {
        context.go('/pairing/create');
        return;
      }

      if (shouldShowFirstOpenEnvelope(couple: couple, currentUserId: user.id)) {
        context.go('/welcome_envelope');
        return;
      }

      context.go('/home');
    } catch (e, st) {
      ref.reportError(
        'routing.splash_bootstrap',
        e,
        stack: st,
        source: DiagSource.routing,
        severity: DiagSeverity.warning,
      );
      // A session exists but profile/couple could not load (offline or a
      // hanging request). Login cannot work offline either, so open Home and
      // let it show cached status with its offline banner.
      if (!mounted) return;
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: StarryBackdrop(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(
                  AppIcons.heartFill,
                  size: 56,
                  color: context.starry.accent,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.appTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.appSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 24),
              CircularProgressIndicator(color: context.starry.accent),
            ],
          ),
        ),
      ),
    );
  }
}
