import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/interaction_types.dart';
import '../data/models/interaction_model.dart';
import '../data/repositories/interactions_repository.dart';
import 'auth_provider.dart';
import 'couple_provider.dart';
import 'diagnostics_provider.dart';
import 'supabase_provider.dart';

final interactionsRepositoryProvider = Provider<InteractionsRepository>(
  (ref) => InteractionsRepository(ref.watch(supabaseClientProvider)),
);

/// Matches `CONTRACTS.md` section 5 (`interactionsProvider`).
final interactionsProvider = StreamProvider<List<CoupleInteraction>>((ref) {
  final user = ref.watch(authProvider);
  final couple = ref.watch(currentCoupleProvider).valueOrNull;
  if (user == null || couple == null || !couple.isPaired) {
    return Stream.value(const <CoupleInteraction>[]);
  }

  final repo = ref.watch(interactionsRepositoryProvider);
  final controller = StreamController<List<CoupleInteraction>>();
  RealtimeChannel? channel;
  var closed = false;

  Future<void> emitFresh() async {
    try {
      final items = await repo.fetchRecentInteractions(couple.id);
      if (!closed) {
        controller.add(items);
      }
    } catch (e) {
      unawaited(
        ref.read(appDiagnosticsProvider).record(
              severity: DiagSeverity.error,
              source: DiagSource.repository,
              operation: 'interactions.fetch',
              message: e.toString(),
            ),
      );
    }
  }

  Future<void> start() async {
    await emitFresh();
    channel = repo.subscribeToInteractions(
      coupleId: couple.id,
      onChanged: () {
        if (!closed) {
          unawaited(emitFresh());
        }
      },
    );
  }

  unawaited(start());

  ref.onDispose(() async {
    closed = true;
    if (channel != null) {
      await repo.unsubscribeChannel(channel!);
    }
    await controller.close();
  });

  return controller.stream;
});

/// Oldest valid incoming requestable interaction (`kiss`/`hug`, `sent`, < 24h)
/// for the current user (FIFO queue).
final pendingIncomingRequestProvider = Provider<CoupleInteraction?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;
  final items = ref.watch(interactionsProvider).valueOrNull;
  if (items == null || items.isEmpty) return null;

  final cutoff = DateTime.now().toUtc().subtract(const Duration(hours: 24));
  final pending = items
      .where(
        (i) =>
            i.receiverId == userId &&
            i.status == InteractionRequestStatus.sent &&
            i.interactionType.isRequestable &&
            i.createdAt.isAfter(cutoff),
      )
      .toList()
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

  return pending.isEmpty ? null : pending.first;
});

/// Picks the newest active widget moment (within 3 minutes):
/// - accepted or rejected `kiss` / `hug` (for either sender or receiver), OR
/// - incoming warm interaction (`cheer_up`, `im_here`, `thinking_of_you`, `good_night`).
final activeWidgetMomentProvider = Provider<CoupleInteraction?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return null;
  final items = ref.watch(interactionsProvider).valueOrNull;
  if (items == null || items.isEmpty) return null;

  final now = DateTime.now().toUtc();
  final cutoff = now.subtract(const Duration(minutes: 3));
  final candidates = items.where((i) {
    if (i.interactionType.isRequestable) {
      if (i.status != InteractionRequestStatus.accepted &&
          i.status != InteractionRequestStatus.rejected) {
        return false;
      }
      final at = (i.respondedAt ?? i.createdAt).toUtc();
      return !at.isBefore(cutoff);
    }
    return i.receiverId == userId && !i.createdAt.toUtc().isBefore(cutoff);
  }).toList()
    ..sort((a, b) {
      final atA = (a.respondedAt ?? a.createdAt).toUtc();
      final atB = (b.respondedAt ?? b.createdAt).toUtc();
      return atB.compareTo(atA);
    });

  return candidates.isEmpty ? null : candidates.first;
});
