import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/interaction_types.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../data/models/interaction_model.dart';
import '../../../providers/diagnostics_provider.dart';
import '../../../providers/interactions_provider.dart';
import '../../../providers/notifications_provider.dart';

/// Calm incoming request banner for `kiss` / `hug` with explicit Accept /
/// Not-right-now actions (ADR-ENV-15).
class InteractionRequestBanner extends ConsumerStatefulWidget {
  const InteractionRequestBanner({
    super.key,
    required this.request,
    this.senderIsGirl = false,
    this.onResponded,
  });

  final CoupleInteraction request;
  final bool senderIsGirl;
  final void Function(InteractionRequestStatus status)? onResponded;

  @override
  ConsumerState<InteractionRequestBanner> createState() =>
      _InteractionRequestBannerState();
}

class _InteractionRequestBannerState
    extends ConsumerState<InteractionRequestBanner> {
  bool _isResponding = false;
  bool _responded = false;

  String _gestureLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final base = switch (widget.request.interactionType) {
      InteractionType.kiss => l10n.interaction_kiss,
      InteractionType.hug => l10n.interaction_hug,
      InteractionType.cheerUp => l10n.interaction_cheer_up,
      InteractionType.imHere => l10n.interaction_im_here,
      InteractionType.thinkingOfYou => l10n.interaction_thinking_of_you,
      InteractionType.goodNight => l10n.interaction_good_night,
    };
    final variant = widget.request.variant;
    if (widget.request.interactionType == InteractionType.kiss &&
        variant != null) {
      final vLabel = switch (variant) {
        KissVariant.cheek => l10n.kissVariantCheek,
        KissVariant.head => l10n.kissVariantHead,
      };
      return '$base ($vLabel)';
    }
    return base;
  }

  Future<void> _respond(InteractionRequestStatus status) async {
    if (_isResponding) return;
    // Two quick taps (or an accept racing a reject) must produce exactly one
    // response: the DB trigger rejects the second, and this flag keeps the
    // second tap from even leaving the device.
    setState(() => _isResponding = true);
    try {
      await ref.read(interactionsRepositoryProvider).respondToInteraction(
            interactionId: widget.request.id,
            status: status,
          );
      ref.invalidate(interactionsProvider);
      unawaited(
        ref
            .read(notificationsRepositoryProvider)
            .dispatchPush(
              'interaction',
              subtype: status.id,
              interactionId: widget.request.id,
              interactionType: widget.request.interactionType.id,
              variant: widget.request.variant?.id,
              status: status.id,
            )
            .catchError((_) {}),
      );
      if (_responded) return;
      _responded = true;
      widget.onResponded?.call(status);
    } catch (e) {
      unawaited(
        ref.read(appDiagnosticsProvider).record(
              severity: DiagSeverity.error,
              source: DiagSource.ui,
              operation: 'interactions.respond',
              message: e.toString(),
            ),
      );
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedErrorMessage(l10n, e))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isResponding = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.starry;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Card(
      color: tokens.glassSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(color: tokens.glassBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              (widget.senderIsGirl
                      ? l10n.interactionRequestTitle_girl
                      : l10n.interactionRequestTitle)(_gestureLabel(context)),
              style: theme.textTheme.titleMedium?.copyWith(
                color: tokens.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: _isResponding
                      ? null
                      : () => _respond(InteractionRequestStatus.accepted),
                  child: _isResponding
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.button_accept_request),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: tokens.textSecondary,
                  ),
                  onPressed: _isResponding
                      ? null
                      : () => _respond(InteractionRequestStatus.rejected),
                  child: Text(l10n.button_decline_request),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
