import 'package:between_us/core/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
import '../../../shared/animations/celebration_burst.dart';
import '../../../shared/animations/motion_policy.dart';
import '../../../shared/utils/app_haptics.dart';
import '../../../shared/widgets/inline_error_banner.dart';
import '../../../shared/widgets/starry_app_bar.dart';
import '../../../shared/widgets/starry_backdrop.dart';

IconData _sweetJarCategoryIcon(SweetJarCategory category) {
  switch (category) {
    case SweetJarCategory.general:
      return AppIcons.sparkles;
    case SweetJarCategory.missMe:
      return AppIcons.heart;
    case SweetJarCategory.sad:
      return AppIcons.careHeart;
    case SweetJarCategory.studying:
      return AppIcons.book;
    case SweetJarCategory.morning:
      return AppIcons.sun;
  }
}

String localizedSweetJarCategory(
  AppLocalizations l10n,
  SweetJarCategory category, {
  bool isGirl = false,
}) {
  switch (category) {
    case SweetJarCategory.general:
      return l10n.sweetJarCategoryGeneral;
    case SweetJarCategory.missMe:
      return isGirl
          ? l10n.sweetJarCategoryMissMe_girl
          : l10n.sweetJarCategoryMissMe;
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
  int _drawCount = 0;
  String? _error;
  VoidCallback? _cancelHaptic;

  @override
  void dispose() {
    _cancelHaptic?.call();
    super.dispose();
  }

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
    final picked = SweetJarDrawHelper.drawRandomNote(
      notes: notes,
      categoryFilter: _selectedFilter,
      lastDrawnId: _lastDrawnId,
    );
    _cancelHaptic?.call();
    if (picked != null) {
      _cancelHaptic = AppHaptics.celebrate();
    } else {
      AppHaptics.softImpact();
    }
    setState(() {
      _drawnNote = picked;
      _lastDrawnId = picked?.id;
      if (picked != null) _drawCount++;
    });
  }

  Future<void> _openEditor({SweetJarNote? existing}) async {
    final couple = ref.read(currentCoupleProvider).valueOrNull;
    if (couple == null || !couple.isPaired) return;
    final initialCategory =
        existing?.category ?? _selectedFilter ?? SweetJarCategory.general;
    final isGirl =
        ref.read(currentProfileProvider).valueOrNull?.avatarType ==
            AvatarType.girl;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _SweetJarEditorSheet(
        existing: existing,
        initialCategory: initialCategory,
        isGirl: isGirl,
        onSave: (category, text) async {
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
          _cancelHaptic?.call();
          _cancelHaptic = AppHaptics.confirm();
        },
        onError: (e, st) => ref.reportError('jar.save', e, stack: st),
      ),
    );
  }

  Future<void> _confirmDelete(SweetJarNote note) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.sweetJarTitle),
        content: Text(l10n.sweetJarDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, kMinTouchTarget),
              backgroundColor: ctx.starry.errorSurface,
              foregroundColor: ctx.starry.errorText,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.button_delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    AppHaptics.softImpact();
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
    final partnerProfile = ref.watch(partnerProfileProvider).valueOrNull;
    final couple = ref.watch(currentCoupleProvider).valueOrNull;
    final shouldAnimate = MotionPolicy.shouldAnimate(
      context,
      profileReduceMotion: myProfile?.reduceMotion ?? false,
      appResumed: ref.watch(appLifecycleResumedProvider),
    );
    final isGirl = myProfile?.avatarType == AvatarType.girl;
    final notesAsync = ref.watch(sweetJarProvider);
    final allNotes = notesAsync.valueOrNull ?? const <SweetJarNote>[];
    final filteredNotes = _selectedFilter == null
        ? allNotes
        : allNotes.where((n) => n.category == _selectedFilter).toList();
    final now = DateTime.now().toUtc();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: StarryAppBar(
        title: l10n.sweetJarTitle,
      ),
      body: StarryBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    label: Text(l10n.sweetJarAllCategories),
                    selected: _selectedFilter == null,
                    onSelected: (_) {
                      AppHaptics.tap();
                      setState(() {
                        _selectedFilter = null;
                        _drawnNote = null;
                      });
                    },
                  ),
                  ...SweetJarCategory.values.map((cat) {
                    final isSelected = _selectedFilter == cat;
                    return ChoiceChip(
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                      showCheckmark: false,
                      selectedColor:
                          context.starry.accent.withValues(alpha: 0.24),
                      side: BorderSide(
                        color: isSelected
                            ? context.starry.accent
                            : context.starry.controlBorder,
                        width: isSelected ? 1.5 : 1,
                      ),
                      avatar: Icon(
                        _sweetJarCategoryIcon(cat),
                        size: 18,
                        color: isSelected
                            ? context.starry.accentOnSurface
                            : context.starry.textSecondary,
                      ),
                      label: Text(
                        localizedSweetJarCategory(
                          l10n,
                          cat,
                          isGirl: isGirl,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (_) {
                        AppHaptics.tap();
                        setState(() {
                          _selectedFilter = cat;
                          _drawnNote = null;
                        });
                      },
                    );
                  }),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (_drawnNote != null && shouldAnimate)
                        CelebrationBurst(
                          animate: shouldAnimate,
                          playOnceId: 'jar_$_drawCount',
                          size: 180,
                        ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_drawnNote != null) ...[
                            Builder(
                              builder: (context) {
                                final drawnCard = Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      localizedSweetJarCategory(
                                        l10n,
                                        _drawnNote!.category,
                                        isGirl: isGirl,
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: context.starry.accentOnSurface,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _drawnNote!.content,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${_authorLabel(authorId: _drawnNote!.authorId, currentUserId: currentUserId, myName: myProfile?.displayName, partnerName: partnerProfile?.displayName)} · ${TimestampFormatter.formatAge(createdAt: _drawnNote!.createdAt, nowLabel: l10n.time_now, minutesAgo: l10n.time_minutes_ago, hoursAgo: l10n.time_hours_ago, daysAgo: l10n.time_days_ago, now: now)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                );
                                if (!shouldAnimate) return drawnCard;
                                return drawnCard
                                    .animate(key: ValueKey('draw_$_drawCount'))
                                    .fadeIn(duration: 300.ms)
                                    .scale(
                                      begin: const Offset(0.92, 0.92),
                                      end: const Offset(1.0, 1.0),
                                      duration: 360.ms,
                                      curve: Curves.easeOutBack,
                                    );
                              },
                            ),
                            const SizedBox(height: 12),
                          ],
                          FilledButton.icon(
                            onPressed: filteredNotes.isEmpty
                                ? null
                                : () => _drawRandom(allNotes),
                            icon: const Icon(AppIcons.sparklesFill, size: 18),
                            label: Text(
                              _drawnNote == null
                                  ? l10n.sweetJarDrawButton
                                  : l10n.sweetJarDrawAgainButton,
                            ),
                          ),
                        ],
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
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _sweetJarCategoryIcon(note.category),
                                        size: 14,
                                        color: context.starry.accentOnSurface,
                                      ),
                                      const SizedBox(width: AppSpacing.s8),
                                      Text(
                                        localizedSweetJarCategory(
                                          l10n,
                                          note.category,
                                          isGirl: isGirl,
                                        ),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                if (isAuthor) ...[
                                  IconButton(
                                    tooltip: l10n.sweetJarEditTitle,
                                    color: context.starry.textSecondary
                                        .withValues(alpha: 0.78),
                                    icon: const Icon(AppIcons.edit),
                                    onPressed: () =>
                                        _openEditor(existing: note),
                                  ),
                                  IconButton(
                                    tooltip: l10n.sweetJarDeleteConfirm,
                                    color: context.starry.textSecondary
                                        .withValues(alpha: 0.78),
                                    icon: const Icon(AppIcons.delete),
                                    onPressed: () => _confirmDelete(note),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              note.content,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    height: 1.45,
                                    fontWeight: FontWeight.w500,
                                  ),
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
              const SizedBox(height: 48),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
      floatingActionButton: (couple != null && couple.isPaired)
          ? FloatingActionButton.extended(
              onPressed: () => _openEditor(),
              icon: const Icon(AppIcons.editNote),
              label: Text(l10n.sweetJarAddButton),
            )
          : null,
    );
  }
}

class _SweetJarEditorSheet extends StatefulWidget {
  const _SweetJarEditorSheet({
    required this.existing,
    required this.initialCategory,
    required this.isGirl,
    required this.onSave,
    required this.onError,
  });

  final SweetJarNote? existing;
  final SweetJarCategory initialCategory;
  final bool isGirl;
  final Future<void> Function(SweetJarCategory category, String text) onSave;
  final void Function(Object error, StackTrace stack) onError;

  @override
  State<_SweetJarEditorSheet> createState() => _SweetJarEditorSheetState();
}

class _SweetJarEditorSheetState extends State<_SweetJarEditorSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.existing?.content ?? '',
  );
  late SweetJarCategory _category = widget.initialCategory;
  bool _submitting = false;
  String? _dialogError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty || text.length > SweetJarNote.maxChars) {
      return;
    }
    setState(() {
      _submitting = true;
      _dialogError = null;
    });
    try {
      await widget.onSave(_category, text);
      if (mounted) Navigator.of(context).pop();
    } catch (e, st) {
      widget.onError(e, st);
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _submitting = false;
          _dialogError = localizedErrorMessage(l10n, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.starry;
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.existing == null
                ? l10n.sweetJarAddButton
                : l10n.sweetJarEditTitle,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: SweetJarCategory.values.map((cat) {
              final isSelected = _category == cat;
              return ChoiceChip(
                materialTapTargetSize: MaterialTapTargetSize.padded,
                showCheckmark: false,
                selectedColor: tokens.accent.withValues(alpha: 0.24),
                side: BorderSide(
                  color: isSelected ? tokens.accent : tokens.controlBorder,
                  width: isSelected ? 1.5 : 1,
                ),
                avatar: Icon(
                  _sweetJarCategoryIcon(cat),
                  size: 18,
                  color: isSelected
                      ? tokens.accentOnSurface
                      : tokens.textSecondary,
                ),
                label: Text(
                  localizedSweetJarCategory(l10n, cat, isGirl: widget.isGirl),
                ),
                selected: isSelected,
                onSelected: (_) {
                  AppHaptics.tap();
                  setState(() => _category = cat);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLength: SweetJarNote.maxChars,
            maxLines: 3,
            minLines: 2,
            decoration: InputDecoration(
              hintText: widget.isGirl
                  ? l10n.sweetJarInputHint_girl
                  : l10n.sweetJarInputHint,
            ),
          ),
          if (_dialogError != null) ...[
            const SizedBox(height: 8),
            InlineErrorBanner(message: _dialogError!),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
