import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/models/status_model.dart';
import 'auth_provider.dart';
import 'couple_provider.dart';
import 'user_status_provider.dart';

/// Live Realtime stream of partner's status (enforces ADR-ENV-07 via `get_partner_status` RPC
/// and falls back to cached value when offline).
final partnerStatusProvider = StreamProvider<UserStatus?>((ref) {
  final user = ref.watch(authProvider);
  final couple = ref.watch(currentCoupleProvider).valueOrNull;
  if (user == null || couple == null || !couple.isPaired) {
    return Stream.value(null);
  }

  final repo = ref.watch(statusRepositoryProvider);
  final storage = ref.watch(localStatusStorageProvider);
  final controller = StreamController<UserStatus?>();
  RealtimeChannel? channel;
  var closed = false;

  Future<void> emitFresh() async {
    try {
      final latest = await repo.fetchPartnerStatus();
      if (latest != null) {
        await storage.savePartnerStatus(latest);
      }
      if (!closed) {
        controller.add(latest);
      }
    } catch (_) {
      final cached = await storage.loadPartnerStatus(couple.id);
      if (!closed && cached != null) {
        controller.add(cached);
      }
    }
  }

  Future<void> start() async {
    final cached = await storage.loadPartnerStatus(couple.id);
    if (!closed && cached != null) {
      controller.add(cached);
    }

    await emitFresh();

    channel = repo.subscribeToPartnerChanges(
      coupleId: couple.id,
      partnerUserId: couple.partnerIdFor(user.id),
      onStatusChanged: () {
        if (!closed) {
          ref.invalidate(partnerProfileProvider);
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
