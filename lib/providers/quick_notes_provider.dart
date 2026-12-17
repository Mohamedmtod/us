import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models/message_model.dart';

/// Persists customizable quick little-note presets locally in `SharedPreferences`.
///
/// A `null` state means the user has not customized their quick picks yet, so
/// the UI falls back to the avatar-aware localized defaults.
class QuickNotesNotifier extends StateNotifier<List<String>?> {
  QuickNotesNotifier() : super(null) {
    _load();
  }

  static const String storageKey = 'custom_quick_notes_v1';

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.trim().isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final parsed = decoded
          .whereType<String>()
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty && e.length <= LittleNote.maxChars)
          .toList();
      if (mounted) {
        state = parsed;
      }
    } catch (_) {
      // Ignore corrupt local storage and keep defaults.
    }
  }

  Future<void> _save(List<String> notes) async {
    state = List<String>.unmodifiable(notes);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, jsonEncode(notes));
    } catch (_) {
      // Non-fatal in headless test environments.
    }
  }

  /// Appends a new quick note if trimmed text is non-empty, within
  /// [LittleNote.maxChars], and not already present.
  Future<void> addNote(
    String text, {
    required List<String> fallbackDefaults,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || trimmed.length > LittleNote.maxChars) return;
    final current = List<String>.from(state ?? fallbackDefaults);
    if (current.contains(trimmed)) return;
    current.add(trimmed);
    await _save(current);
  }

  /// Replaces the quick note at [index] with [newText] if valid.
  Future<void> replaceNoteAt(
    int index,
    String newText, {
    required List<String> fallbackDefaults,
  }) async {
    final trimmed = newText.trim();
    if (trimmed.isEmpty || trimmed.length > LittleNote.maxChars) return;
    final current = List<String>.from(state ?? fallbackDefaults);
    if (index < 0 || index >= current.length) return;
    current[index] = trimmed;
    await _save(current);
  }

  /// Removes the quick note at [index].
  Future<void> removeNoteAt(
    int index, {
    required List<String> fallbackDefaults,
  }) async {
    final current = List<String>.from(state ?? fallbackDefaults);
    if (index < 0 || index >= current.length) return;
    current.removeAt(index);
    await _save(current);
  }

  /// Clears custom quick notes and restores localized defaults.
  Future<void> resetToDefaults() async {
    state = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(storageKey);
    } catch (_) {
      // Non-fatal in headless test environments.
    }
  }
}

final quickNotesProvider =
    StateNotifierProvider<QuickNotesNotifier, List<String>?>(
  (ref) => QuickNotesNotifier(),
);
