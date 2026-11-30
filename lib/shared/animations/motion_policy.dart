import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/interaction_types.dart';
import '../../data/models/interaction_model.dart';

/// Tracks whether the app is currently in [AppLifecycleState.resumed].
class AppLifecycleMotionNotifier extends StateNotifier<bool>
    with WidgetsBindingObserver {
  AppLifecycleMotionNotifier() : super(_initialResumedState()) {
    WidgetsBinding.instance.addObserver(this);
  }

  static bool _initialResumedState() {
    final state = WidgetsBinding.instance.lifecycleState;
    return state == null || state == AppLifecycleState.resumed;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;
    if (mounted && super.state != resumed) {
      super.state = resumed;
    }
  }

  /// Exposed for unit/widget testing of lifecycle transitions.
  void setLifecycleStateForTest(AppLifecycleState state) {
    didChangeAppLifecycleState(state);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

final appLifecycleResumedProvider =
    StateNotifierProvider<AppLifecycleMotionNotifier, bool>(
  (ref) => AppLifecycleMotionNotifier(),
);

/// Evaluates whether decorative/character animations should run right now.
class MotionPolicy {
  MotionPolicy._();

  static bool evaluate({
    required bool mediaDisableAnimations,
    required bool profileReduceMotion,
    required bool appResumed,
  }) {
    return !mediaDisableAnimations && !profileReduceMotion && appResumed;
  }

  static bool shouldAnimate(
    BuildContext context, {
    bool profileReduceMotion = false,
    bool appResumed = true,
  }) {
    final disableAnimations = MediaQuery.maybeDisableAnimationsOf(context) ??
        MediaQuery.maybeOf(context)?.disableAnimations ??
        false;
    return evaluate(
      mediaDisableAnimations: disableAnimations,
      profileReduceMotion: profileReduceMotion,
      appResumed: appResumed,
    );
  }
}

/// Pure selector ensuring incoming takeover gestures (`hug`, `kiss`, `cheer_up`)
/// are handled and marked `viewed_at` at most once per interaction ID.
class TakeoverTracker {
  TakeoverTracker._();

  static bool isTakeoverType(InteractionType type) {
    return type == InteractionType.hug ||
        type == InteractionType.kiss ||
        type == InteractionType.cheerUp;
  }

  static CoupleInteraction? pickNextTakeover({
    required List<CoupleInteraction> interactions,
    required String? currentUserId,
    required Set<String> handledIds,
  }) {
    if (currentUserId == null) return null;
    for (final item in interactions) {
      if (item.receiverId == currentUserId &&
          item.viewedAt == null &&
          isTakeoverType(item.interactionType) &&
          !handledIds.contains(item.id)) {
        return item;
      }
    }
    return null;
  }
}
