import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/widget_sync/data/home_widget_service.dart';
import 'auth_provider.dart';
import 'character_scene_provider.dart';
import 'couple_provider.dart';
import 'diagnostics_provider.dart';
import 'interactions_provider.dart';
import 'messages_provider.dart';
import 'partner_status_provider.dart';
import 'theme_mode_provider.dart';
import 'user_status_provider.dart';
import 'widget_settings_provider.dart';

final homeWidgetServiceProvider = Provider<HomeWidgetService>(
  (ref) => HomeWidgetService(),
);

/// Matches `CONTRACTS.md` section 5 (`widgetPayloadProvider`) and auto-syncs
/// whenever local status, Realtime partner status, notes, or profile changes.
final widgetPayloadProvider = Provider<Map<String, String>>((ref) {
  final myProfile = ref.watch(currentProfileProvider).valueOrNull;
  final partnerProfile = ref.watch(partnerProfileProvider).valueOrNull;
  final myStatus = ref.watch(userStatusProvider).status;
  final partnerStatus = ref.watch(partnerStatusProvider).valueOrNull;
  final manifestKeys =
      ref.watch(characterManifestKeysProvider).valueOrNull ?? const <String>{};
  final pendingRequest = ref.watch(pendingIncomingRequestProvider);
  final activeMoment = ref.watch(activeWidgetMomentProvider);
  final notes = ref.watch(messagesProvider).valueOrNull;
  final latestNote = (notes != null && notes.isNotEmpty) ? notes.first : null;
  final themePreset = ref.watch(themePresetProvider);
  final widgetSettings = ref.watch(widgetSettingsProvider);

  final payload = WidgetPayloadBuilder.build(
    myProfile: myProfile,
    myStatus: myStatus,
    partnerProfile: partnerProfile,
    partnerStatus: partnerStatus,
    manifestKeys: manifestKeys,
    pendingIncomingRequest: pendingRequest,
    activeMoment: activeMoment,
    latestNote: latestNote,
    themePreset: themePreset,
    settings: widgetSettings,
  );

  if (myProfile != null) {
    final service = ref.read(homeWidgetServiceProvider);
    unawaited(
      service.syncPayload(payload).catchError((Object e, StackTrace s) {
        ref.reportError(
          'widget_sync.sync_payload',
          e,
          stack: s,
          source: DiagSource.widgetSync,
          severity: DiagSeverity.warning,
        );
      }),
    );
  }

  return payload;
});
