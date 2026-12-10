import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../data/models/couple_model.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../shared/widgets/starry_backdrop.dart';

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
String resolveWelcomeEnvelopeText(String? rawMessage, String fallbackDefault) {
  final trimmed = rawMessage?.trim() ?? '';
  return trimmed.isEmpty ? fallbackDefault : trimmed;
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
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _opened = false;
  bool _marking = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openEnvelope(Couple? couple) async {
    if (_opened) return;
    HapticFeedback.lightImpact();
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
    final messageText = resolveWelcomeEnvelopeText(
      couple?.welcomeMessage,
      l10n.welcomeEnvelopeDefaultMessage,
    );

    return Scaffold(
      appBar: widget.isReplay
          ? AppBar(title: Text(l10n.welcomeEnvelopeTitle))
          : null,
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
                    Text(
                      l10n.welcomeEnvelopeTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 24),
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        final scale = 0.96 + (_controller.value * 0.04);
                        return Transform.scale(scale: scale, child: child);
                      },
                      child: Card(
                        child: InkWell(
                          onTap: _opened ? null : () => _openEnvelope(couple),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              child: !_opened
                                  ? Column(
                                      key: const ValueKey('sealed'),
                                      children: [
                                        ExcludeSemantics(
                                          child: Icon(
                                            Icons.mark_email_unread_rounded,
                                            size: 64,
                                            color: context.starry.accent,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          (ref
                                                      .watch(
                                                        currentProfileProvider,
                                                      )
                                                      .valueOrNull
                                                      ?.avatarType ==
                                                  AvatarType.girl)
                                              ? l10n.welcomeEnvelopeTapToOpen_girl
                                              : l10n.welcomeEnvelopeTapToOpen,
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      key: const ValueKey('opened'),
                                      children: [
                                        ExcludeSemantics(
                                          child: Icon(
                                            Icons.drafts_rounded,
                                            size: 48,
                                            color: context.starry.accent,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          messageText,
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge
                                              ?.copyWith(
                                                height: 1.5,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_opened)
                      FilledButton(
                        onPressed: _finish,
                        child: Text(
                          (ref
                                      .watch(currentProfileProvider)
                                      .valueOrNull
                                      ?.avatarType ==
                                  AvatarType.girl)
                              ? l10n.welcomeEnvelopeEnterSpace_girl
                              : l10n.welcomeEnvelopeEnterSpace,
                        ),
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
