import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/models/message_model.dart';
import '../data/repositories/messages_repository.dart';
import 'auth_provider.dart';
import 'couple_provider.dart';
import 'supabase_provider.dart';

final messagesRepositoryProvider = Provider<MessagesRepository>(
  (ref) => MessagesRepository(ref.watch(supabaseClientProvider)),
);

final messagesProvider = StreamProvider<List<LittleNote>>((ref) {
  final user = ref.watch(authProvider);
  final couple = ref.watch(currentCoupleProvider).valueOrNull;
  if (user == null || couple == null || !couple.isPaired) {
    return Stream.value(const <LittleNote>[]);
  }

  final repo = ref.watch(messagesRepositoryProvider);
  final controller = StreamController<List<LittleNote>>();
  RealtimeChannel? channel;
  var closed = false;

  Future<void> emitFresh() async {
    try {
      final notes = await repo.fetchRecentNotes(couple.id);
      if (!closed) {
        controller.add(notes);
      }
    } catch (_) {
      if (!closed && !controller.hasListener) return;
    }
  }

  Future<void> start() async {
    await emitFresh();
    channel = repo.subscribeToNotes(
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
