import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/models/sweet_jar_note_model.dart';
import '../data/repositories/sweet_jar_repository.dart';
import 'auth_provider.dart';
import 'couple_provider.dart';
import 'supabase_provider.dart';

final sweetJarRepositoryProvider = Provider<SweetJarRepository>(
  (ref) => SweetJarRepository(ref.watch(supabaseClientProvider)),
);

/// Matches `CONTRACTS.md` section 5 (`sweetJarProvider`) with live Realtime sync.
final sweetJarProvider = StreamProvider<List<SweetJarNote>>((ref) {
  final user = ref.watch(authProvider);
  final couple = ref.watch(currentCoupleProvider).valueOrNull;
  if (user == null || couple == null || !couple.isPaired) {
    return Stream.value(const <SweetJarNote>[]);
  }

  final repo = ref.watch(sweetJarRepositoryProvider);
  final controller = StreamController<List<SweetJarNote>>();
  RealtimeChannel? channel;
  var closed = false;

  Future<void> emitFresh() async {
    try {
      final notes = await repo.fetchNotes(couple.id);
      if (!closed) {
        controller.add(notes);
      }
    } catch (_) {}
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
