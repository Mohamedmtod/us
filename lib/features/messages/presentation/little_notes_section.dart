import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/error_messages.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../core/utils/timestamp_formatter.dart';
import '../../../data/models/message_model.dart';
import '../../../data/models/user_model.dart';
import '../../../providers/diagnostics_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../providers/messages_provider.dart';
import '../../../providers/notifications_provider.dart';
import '../../../providers/quick_notes_provider.dart';
import '../../../shared/animations/floating_feedback_burst.dart';
import '../../../shared/animations/motion_policy.dart';
import '../../../shared/utils/app_haptics.dart';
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
  int _sendBurstCount = 0;
  String? _error;
  VoidCallback? _cancelHaptic;

  @override
  void dispose() {
    _cancelHaptic?.call();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendNote() async {
    final couple = ref.read(currentCoupleProvider).valueOrNull;
    if (couple == null || !couple.isPaired) return;
    final text = _controller.text.trim();
    if (text.isEmpty || text.length > LittleNote.maxChars) return;

    _cancelHaptic?.call();
    _cancelHaptic = AppHaptics.confirm();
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
      if (mounted) {
        setState(() => _sendBurstCount++);
      }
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

  Future<void> _openEditDialog(
    BuildContext context, {
    required int index,
    required String initialText,
    required List<String> fallbackDefaults,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final editController = TextEditingController(text: initialText);
    final saved = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.quickNotesEditTitle),
        content: TextField(
          controller: editController,
          autofocus: true,
          maxLength: LittleNote.maxChars,
          decoration: InputDecoration(
            hintText: l10n.quickNotesAddHint,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, kMinTouchTarget),
            ),
            onPressed: () =>
                Navigator.of(dialogContext).pop(editController.text.trim()),
            child: Text(l10n.quickNotesSaveButton),
          ),
        ],
      ),
    );
    editController.dispose();
    if (saved != null && saved.isNotEmpty) {
      await ref.read(quickNotesProvider.notifier).replaceNoteAt(
            index,
            saved,
            fallbackDefaults: fallbackDefaults,
          );
    }
  }

  Future<void> _openManageSheet(
    BuildContext context,
    List<String> defaultQuickPicks,
  ) async {
    final addController = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.starry.sheetSurface,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Consumer(
          builder: (context, sheetRef, _) {
            final l10n = AppLocalizations.of(context)!;
            final scheme = Theme.of(context).colorScheme;
            final customPicks = sheetRef.watch(quickNotesProvider);
            final activePicks = customPicks ?? defaultQuickPicks;
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;

            return Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.quickNotesManageTitle,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                      if (customPicks != null)
                        TextButton(
                          onPressed: () {
                            AppHaptics.tap();
                            sheetRef
                                .read(quickNotesProvider.notifier)
                                .resetToDefaults();
                          },
                          child: Text(l10n.quickNotesResetButton),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: addController,
                          maxLength: LittleNote.maxChars,
                          decoration: InputDecoration(
                            hintText: l10n.quickNotesAddHint,
                            counterText: '',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                        onPressed: () async {
                          final text = addController.text.trim();
                          if (text.isEmpty) return;
                          AppHaptics.tap();
                          await sheetRef
                              .read(quickNotesProvider.notifier)
                              .addNote(
                                text,
                                fallbackDefaults: defaultQuickPicks,
                              );
                          addController.clear();
                        },
                        child: Text(l10n.quickNotesAddButton),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: activePicks.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        color: scheme.outline.withValues(alpha: 0.16),
                      ),
                      itemBuilder: (context, index) {
                        final item = activePicks[index];
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(item),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: l10n.button_edit,
                                icon: const Icon(AppIcons.edit, size: 20),
                                onPressed: () {
                                  AppHaptics.tap();
                                  _openEditDialog(
                                    context,
                                    index: index,
                                    initialText: item,
                                    fallbackDefaults: defaultQuickPicks,
                                  );
                                },
                              ),
                              IconButton(
                                tooltip: l10n.button_delete,
                                icon: const Icon(
                                  AppIcons.delete,
                                  size: 20,
                                ),
                                onPressed: () {
                                  AppHaptics.tap();
                                  sheetRef
                                      .read(quickNotesProvider.notifier)
                                      .removeNoteAt(
                                        index,
                                        fallbackDefaults: defaultQuickPicks,
                                      );
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    addController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final myProfile = ref.watch(currentProfileProvider).valueOrNull;
    final partnerProfile = ref.watch(partnerProfileProvider).valueOrNull;
    final currentUserId = ref.watch(currentUserIdProvider);
    final isGirl = myProfile?.avatarType == AvatarType.girl;
    final shouldAnimate = MotionPolicy.shouldAnimate(
      context,
      profileReduceMotion: myProfile?.reduceMotion ?? false,
      appResumed: ref.watch(appLifecycleResumedProvider),
    );
    ref.watch(currentCoupleProvider);
    final notesAsync = ref.watch(messagesProvider);

    final defaultQuickPicks = [
      isGirl ? l10n.notesQuickPick1_girl : l10n.notesQuickPick1,
      l10n.notesQuickPick2,
      isGirl ? l10n.notesQuickPick3_girl : l10n.notesQuickPick3,
      isGirl ? l10n.notesQuickPick4_girl : l10n.notesQuickPick4,
    ];
    final quickPicks = ref.watch(quickNotesProvider) ?? defaultQuickPicks;

    return FloatingFeedbackBurst(
      triggerCount: _sendBurstCount,
      animate: shouldAnimate,
      child: Card(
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...quickPicks.asMap().entries.map((entry) {
                  final index = entry.key;
                  final pick = entry.value;
                  return GestureDetector(
                    onLongPress: () {
                      AppHaptics.tap();
                      _openEditDialog(
                        context,
                        index: index,
                        initialText: pick,
                        fallbackDefaults: defaultQuickPicks,
                      );
                    },
                    child: ActionChip(
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      label: Text(pick),
                      onPressed: () {
                        AppHaptics.tap();
                        setState(() {
                          _controller.text = pick;
                          _controller.selection = TextSelection.fromPosition(
                            TextPosition(offset: pick.length),
                          );
                        });
                      },
                    ),
                  );
                }),
                Tooltip(
                  message: l10n.quickNotesManageTooltip,
                  child: ActionChip(
                    key: const ValueKey('quick_notes_add_chip'),
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    label: const Icon(AppIcons.add, size: 18),
                    onPressed: () {
                      AppHaptics.tap();
                      _openManageSheet(context, defaultQuickPicks);
                    },
                  ),
                ),
              ],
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
                      : const Icon(AppIcons.send),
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
                    l10n.notesEmpty,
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
                    final card = Padding(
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
                    if (!shouldAnimate) return card;
                    return card
                        .animate(key: ValueKey(note.id))
                        .fadeIn(duration: 280.ms)
                        .slideY(begin: 0.08, end: 0, duration: 280.ms);
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    ),
    );
  }
}
