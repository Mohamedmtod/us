import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/sweet_jar_categories.dart';
import '../../../core/errors/error_messages.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/theme/starry_tokens.dart';
import '../../../core/utils/timestamp_formatter.dart';
import '../../../data/models/sweet_jar_note_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/sweet_jar_repository.dart';
import '../../../providers/diagnostics_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/couple_provider.dart';
import '../../../providers/sweet_jar_provider.dart';
import '../../../shared/widgets/inline_error_banner.dart';
import '../../../shared/widgets/starry_backdrop.dart';

String localizedSweetJarCategory(
  AppLocalizations l10n,
  SweetJarCategory category,
) {
  switch (category) {
    case SweetJarCategory.general:
      return l10n.sweetJarCategoryGeneral;
    case SweetJarCategory.missMe:
      return l10n.sweetJarCategoryMissMe;
    case SweetJarCategory.sad:
      return l10n.sweetJarCategorySad;
    case SweetJarCategory.studying:
      return l10n.sweetJarCategoryStudying;
    case SweetJarCategory.morning:
      return l10n.sweetJarCategoryMorning;
  }
}

class SweetJarScreen extends ConsumerStatefulWidget {
  const SweetJarScreen({super.key});

  @override
  ConsumerState<SweetJarScreen> createState() => _SweetJarScreenState();
}

class _SweetJarScreenState extends ConsumerState<SweetJarScreen> {
  SweetJarCategory? _selectedFilter;
  SweetJarNote? _drawnNote;
  String? _lastDrawnId;
  String? _error;

  String _authorLabel({
    required String authorId,
    required String? currentUserId,
    required String? myName,
    required String? partnerName,
  }) {
    if (authorId == currentUserId) return myName ?? '...';
    return partnerName ?? '...';
  }

  void _drawRandom(List<SweetJarNote> notes) {
    HapticFeedback.mediumImpact();
    final picked = SweetJarDrawHelper.drawRandomNote(
      notes: notes,
      categoryFilter: _selectedFilter,
      lastDrawnId: _lastDrawnId,
    );
    setState(() {
      _drawnNote = picked;
      _lastDrawnId = picked?.id;
    });
  }

  Future<void> _openEditor({SweetJarNote? existing}) async {
    final couple = ref.read(currentCoupleProvider).valueOrNull;
    if (couple == null || !couple.isPaired) return;
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: existing?.content ?? '');
    var category =
        existing?.category ?? _selectedFilter ?? SweetJarCategory.general;
    var submitting = false;
    String? dialogError;

    final isGirl =
        ref.read(currentProfileProvider).valueOrNull?.avatarType ==
            AvatarType.girl;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.viewInsetsOf(ctx).bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                existing == null ? l10n.sweetJarAddButton : l10n.sweetJarEditTitle,
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: SweetJarCategory.values.map((cat) {
                  return ChoiceChip(
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    label: Text(localizedSweetJarCategory(l10n, cat)),
                    selected: category == cat,
                    onSelected: (_) => setModalState(() => category = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                maxLength: SweetJarNote.maxChars,
                maxLines: 3,
                minLines: 2,
                decoration: InputDecoration(
                  hintText:
                      isGirl ? l10n.sweetJarInputHint_girl : l10n.sweetJarInputHint,
                ),
              ),
              if (dialogError != null) ...[
                const SizedBox(height: 8),
                InlineErrorBanner(message: dialogError!),
              ],
              const SizedBox(height: 12),
              FilledButton(
                onPressed: submitting
                    ? null
                    : () async {
                        final text = controller.text.trim();
                        if (text.isEmpty || text.length > SweetJarNote.maxChars) {
                          return;
                        }
                        setModalState(() {
                          submitting = true;
                          dialogError = null;
                        });
                        try {
                          final repo = ref.read(sweetJarRepositoryProvider);
                          if (existing == null) {
                            await repo.createNote(
                              coupleId: couple.id,
                              category: category,
                              content: text,
                            );
                          } else {
                            await repo.updateNote(
                              noteId: existing.id,
                              category: category,
                              content: text,
                            );
                          }
                          ref.invalidate(sweetJarProvider);
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        } catch (e, st) {
                          ref.reportError('jar.save', e, stack: st);
                          setModalState(() {
                            submitting = false;
                            dialogError = localizedErrorMessage(l10n, e);
                          });
                        }
                      },
                child: Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
    controller.dispose();
  }

  Future<void> _confirmDelete(SweetJarNote note) async {
    final l10n = AppLocalizations.of(context)!;
    final isGirl =
        ref.read(currentProfileProvider).valueOrNull?.avatarType ==
        AvatarType.girl;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.sweetJarTitle),
        content: Text(
          isGirl ? l10n.sweetJarDeleteConfirm_girl : l10n.sweetJarDeleteConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref.read(sweetJarRepositoryProvider).deleteNote(note.id);
      if (_drawnNote?.id == note.id && mounted) {
        setState(() => _drawnNote = null);
      }
      ref.invalidate(sweetJarProvider);
    } catch (e, st) {
      ref.reportError('jar.delete', e, stack: st);
      if (mounted) setState(() => _error = localizedErrorMessage(l10n, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final currentUserId = ref.watch(currentUserIdProvider);
    final myProfile = ref.watch(currentProfileProvider).valueOrNull;
    final isGirl = myProfile?.avatarType == AvatarType.girl;
    final partnerProfile = ref.watch(partnerProfileProvider).valueOrNull;
    final couple = ref.watch(currentCoupleProvider).valueOrNull;
    final notesAsync = ref.watch(sweetJarProvider);
    final allNotes = notesAsync.valueOrNull ?? const <SweetJarNote>[];
    final filteredNotes = _selectedFilter == null
        ? allNotes
        : allNotes.where((n) => n.category == _selectedFilter).toList();
    final now = DateTime.now().toUtc();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.sweetJarTitle),
        actions: [
          if (couple != null && couple.isPaired)
            IconButton(
              tooltip: l10n.sweetJarAddButton,
              icon: const Icon(Icons.add_rounded),
              onPressed: () => _openEditor(),
            ),
        ],
      ),
      body: StarryBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        materialTapTargetSize: MaterialTapTargetSize.padded,
                        label: Text(l10n.sweetJarAllCategories),
                        selected: _selectedFilter == null,
                        onSelected: (_) => setState(() {
                          _selectedFilter = null;
                          _drawnNote = null;
                        }),
                      ),
                    ),
                    ...SweetJarCategory.values.map((cat) {
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          materialTapTargetSize: MaterialTapTargetSize.padded,
                          label: Text(localizedSweetJarCategory(l10n, cat)),
                          selected: _selectedFilter == cat,
                          onSelected: (_) => setState(() {
                            _selectedFilter = cat;
                            _drawnNote = null;
                          }),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_drawnNote != null) ...[
                        Text(
                          localizedSweetJarCategory(l10n, _drawnNote!.category),
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(color: context.starry.accentOnSurface),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _drawnNote!.content,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_authorLabel(authorId: _drawnNote!.authorId, currentUserId: currentUserId, myName: myProfile?.displayName, partnerName: partnerProfile?.displayName)} · ${TimestampFormatter.formatAge(createdAt: _drawnNote!.createdAt, nowLabel: l10n.time_now, minutesAgo: l10n.time_minutes_ago, hoursAgo: l10n.time_hours_ago, daysAgo: l10n.time_days_ago, now: now)}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 12),
                      ],
                      FilledButton.icon(
                        onPressed: filteredNotes.isEmpty
                            ? null
                            : () => _drawRandom(allNotes),
                        icon: const Icon(Icons.auto_awesome_rounded),
                        label: Text(
                          _drawnNote == null
                              ? l10n.sweetJarDrawButton
                              : l10n.sweetJarDrawAgainButton,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                InlineErrorBanner(message: _error!),
              ],
              const SizedBox(height: 16),
              if (filteredNotes.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      allNotes.isEmpty
                          ? l10n.sweetJarEmpty
                          : l10n.sweetJarEmptyCategory,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                )
              else
                ...filteredNotes.map((note) {
                  final isAuthor = note.authorId == currentUserId;
                  final author = _authorLabel(
                    authorId: note.authorId,
                    currentUserId: currentUserId,
                    myName: myProfile?.displayName,
                    partnerName: partnerProfile?.displayName,
                  );
                  final relTime = TimestampFormatter.formatAge(
                    createdAt: note.createdAt,
                    nowLabel: l10n.time_now,
                    minutesAgo: l10n.time_minutes_ago,
                    hoursAgo: l10n.time_hours_ago,
                    daysAgo: l10n.time_days_ago,
                    now: now,
                  );

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: context.starry.accent
                                        .withValues(alpha: 0.2),
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.pill),
                                  ),
                                  child: Text(
                                    localizedSweetJarCategory(
                                      l10n,
                                      note.category,
                                    ),
                                    style:
                                        Theme.of(context).textTheme.labelSmall,
                                  ),
                                ),
                                const Spacer(),
                                if (isAuthor) ...[
                                  IconButton(
                                    tooltip: l10n.sweetJarEditTitle,
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () =>
                                        _openEditor(existing: note),
                                  ),
                                  IconButton(
                                    tooltip: isGirl
                                        ? l10n.sweetJarDeleteConfirm_girl
                                        : l10n.sweetJarDeleteConfirm,
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => _confirmDelete(note),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              note.content,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$author · $relTime',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
      floatingActionButton: (couple != null && couple.isPaired)
          ? FloatingActionButton.extended(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.edit_note_rounded),
              label: Text(l10n.sweetJarAddButton),
            )
          : null,
    );
  }
}
