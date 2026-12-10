import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/utils/timestamp_formatter.dart';
import '../../../data/models/message_model.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/diagnostics_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../providers/messages_provider.dart';
import '../../../providers/notifications_provider.dart';
import '../../../shared/widgets/inline_error_banner.dart';

class LittleNotesSection extends ConsumerStatefulWidget {
  const LittleNotesSection({super.key, required this.now});

  final DateTime now;

  @override
  ConsumerState<LittleNotesSection> createState() => _LittleNotesSectionState();
}

class _LittleNotesSectionState extends ConsumerState<LittleNotesSection> {
  final _controller = TextEditingController();
  bool _isSending = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendNote() async {
    final couple = ref.read(currentCoupleProvider).valueOrNull;
    if (couple == null || !couple.isPaired) return;
    final text = _controller.text.trim();
    if (text.isEmpty || text.length > LittleNote.maxChars) return;

    HapticFeedback.lightImpact();
    setState(() {
      _isSending = true;
      _error = null;
    });

    try {
      await ref.read(messagesRepositoryProvider).sendNote(
            coupleId: couple.id,
            content: text,
          );
      _controller.clear();
      ref.invalidate(messagesProvider);
      ref.read(notificationsRepositoryProvider).dispatchPush('note');
    } catch (e, st) {
      ref.reportError('notes.send', e, stack: st);
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      final isGirl =
          ref.read(currentProfileProvider).valueOrNull?.avatarType ==
              AvatarType.girl;
      setState(
        () => _error = localizedErrorMessage(
          l10n,
          e,
          rateLimitMessage:
              isGirl ? l10n.notesRateLimitError_girl : l10n.notesRateLimitError,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final myProfile = ref.watch(currentProfileProvider).valueOrNull;
    final partnerProfile = ref.watch(partnerProfileProvider).valueOrNull;
    final currentUserId = ref.watch(currentUserIdProvider);
    final isGirl = myProfile?.avatarType == AvatarType.girl;
    ref.watch(currentCoupleProvider);
    final notesAsync = ref.watch(messagesProvider);

    final quickPicks = [
      isGirl ? l10n.notesQuickPick1_girl : l10n.notesQuickPick1,
      l10n.notesQuickPick2,
      isGirl ? l10n.notesQuickPick3_girl : l10n.notesQuickPick3,
      isGirl ? l10n.notesQuickPick4_girl : l10n.notesQuickPick4,
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.notesSectionTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: quickPicks.map((pick) {
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ActionChip(
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      label: Text(pick),
                      onPressed: () {
                        setState(() {
                          _controller.text = pick;
                          _controller.selection = TextSelection.fromPosition(
                            TextPosition(offset: pick.length),
                          );
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              maxLength: LittleNote.maxChars,
              maxLines: 2,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: isGirl ? l10n.notesInputHint_girl : l10n.notesInputHint,
                suffixIcon: IconButton(
                  tooltip: l10n.button_send,
                  onPressed: _isSending || _controller.text.trim().isEmpty
                      ? null
                      : _sendNote,
                  icon: _isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              InlineErrorBanner(message: _error!),
            ],
            const SizedBox(height: 12),
            notesAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, _) => Text(l10n.error_sync_failed),
              data: (notes) {
                if (notes.isEmpty) {
                  return Text(
                    isGirl ? l10n.notesEmpty_girl : l10n.notesEmpty,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  );
                }

                return Column(
                  children: notes.take(8).map((note) {
                    final isMine = note.senderId == currentUserId;
                    final senderName = isMine
                        ? (myProfile?.displayName ?? '...')
                        : (partnerProfile?.displayName ?? '...');
                    final timeText = TimestampFormatter.formatAge(
                      createdAt: note.createdAt,
                      nowLabel: l10n.time_now,
                      minutesAgo: l10n.time_minutes_ago,
                      hoursAgo: l10n.time_hours_ago,
                      daysAgo: l10n.time_days_ago,
                      now: widget.now,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: scheme.surface.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: scheme.outline.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  senderName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  timeText,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: scheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(note.content),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
