import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Expressive tactile feedback vocabulary for **بينّا (Between Us)**.
///
/// Multi-step patterns (heartbeat, hug embrace, kiss flutter, celebration,
/// soft confirm, gentle decline) schedule staggered `HapticFeedback` pulses.
/// Callers in stateful widgets should register or cancel the returned handle in
/// `dispose()` (or call [cancelAll] on teardown) so no pending timers leak.
abstract final class AppHaptics {
  static final Set<Timer> _pendingTimers = <Timer>{};
  static DateTime _lastSliderTick = DateTime.fromMillisecondsSinceEpoch(0);

  @visibleForTesting
  static bool enableMultiStep = true;

  @visibleForTesting
  static int get pendingTimerCount => _pendingTimers.length;

  /// Cancels every currently scheduled delayed pulse.
  static void cancelAll() {
    for (final timer in List<Timer>.from(_pendingTimers)) {
      timer.cancel();
    }
    _pendingTimers.clear();
  }

  /// Light selection tick for toggles, chips, swatches, and quick picks.
  static void tap() {
    unawaited(HapticFeedback.selectionClick());
  }

  /// Subtle soft impact for status chips, preset buttons, and secondary actions.
  static void softImpact() {
    unawaited(HapticFeedback.lightImpact());
  }

  /// Firm medium tap for primary interactive controls.
  static void mediumImpact() {
    unawaited(HapticFeedback.mediumImpact());
  }

  /// Throttled selection tick for continuous sliders (`>= 45ms` cooldown).
  static void sliderTick({DateTime? now}) {
    final current = now ?? DateTime.now();
    if (current.difference(_lastSliderTick).inMilliseconds < 45) return;
    _lastSliderTick = current;
    unawaited(HapticFeedback.selectionClick());
  }

  /// Warm double-tap confirmation (`light -> medium`).
  static VoidCallback confirm() {
    unawaited(HapticFeedback.lightImpact());
    return _scheduleSteps(const <(int, Future<void> Function())>[
      (65, HapticFeedback.mediumImpact),
    ]);
  }

  /// Soft descending double-tap (`selection -> light`) for gentle declines.
  static VoidCallback gentleDecline() {
    unawaited(HapticFeedback.selectionClick());
    return _scheduleSteps(const <(int, Future<void> Function())>[
      (80, HapticFeedback.lightImpact),
    ]);
  }

  /// Rhythmic lub-dub heartbeat (`medium -> light ... medium -> light`).
  static VoidCallback heartbeat() {
    unawaited(HapticFeedback.mediumImpact());
    return _scheduleSteps(const <(int, Future<void> Function())>[
      (110, HapticFeedback.lightImpact),
      (450, HapticFeedback.mediumImpact),
      (560, HapticFeedback.lightImpact),
    ]);
  }

  /// Warm enveloping embrace (`light -> medium -> heavy -> light`).
  static VoidCallback hugEmbrace() {
    unawaited(HapticFeedback.lightImpact());
    return _scheduleSteps(const <(int, Future<void> Function())>[
      (110, HapticFeedback.mediumImpact),
      (240, HapticFeedback.heavyImpact),
      (390, HapticFeedback.lightImpact),
    ]);
  }

  /// Delicate fluttering kiss (`selection -> light -> medium -> selection`).
  static VoidCallback kissFlutter() {
    unawaited(HapticFeedback.selectionClick());
    return _scheduleSteps(const <(int, Future<void> Function())>[
      (70, HapticFeedback.lightImpact),
      (145, HapticFeedback.mediumImpact),
      (225, HapticFeedback.selectionClick),
    ]);
  }

  /// Joyful escalating celebratory burst (`light -> medium -> heavy`).
  static VoidCallback celebrate() {
    unawaited(HapticFeedback.lightImpact());
    return _scheduleSteps(const <(int, Future<void> Function())>[
      (70, HapticFeedback.mediumImpact),
      (140, HapticFeedback.heavyImpact),
    ]);
  }

  static VoidCallback _scheduleSteps(
    List<(int delayMs, Future<void> Function() action)> steps,
  ) {
    if (!enableMultiStep || steps.isEmpty) {
      return () {};
    }
    final localTimers = <Timer>[];
    for (final (delayMs, action) in steps) {
      late final Timer timer;
      timer = Timer(Duration(milliseconds: delayMs), () {
        _pendingTimers.remove(timer);
        unawaited(action());
      });
      _pendingTimers.add(timer);
      localTimers.add(timer);
    }
    return () {
      for (final timer in localTimers) {
        timer.cancel();
        _pendingTimers.remove(timer);
      }
    };
  }
}
