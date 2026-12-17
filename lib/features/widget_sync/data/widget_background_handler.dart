import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/constants/interaction_types.dart';
import '../../../data/repositories/interactions_repository.dart';
import '../../../data/repositories/notifications_repository.dart';
import '../../../env_config.dart';

const Duration _widgetMomentTtl = Duration(minutes: 3);
const Set<String> _warmInteractionTypes = <String>{
  'cheer_up',
  'im_here',
  'thinking_of_you',
  'good_night',
};

/// Computes the incremental `home_widget` SharedPreferences updates from an
/// incoming FCM `data` payload so the Android home widget reflects incoming
/// hug/kiss requests, responses, and warm interactions even when closed.
Map<String, String> buildWidgetUpdatesFromFcmData(
  Map<String, dynamic> data, {
  DateTime? now,
}) {
  final current = (now ?? DateTime.now()).toUtc();
  final nowIso = current.toIso8601String();
  final expiresIso = current.add(_widgetMomentTtl).toIso8601String();

  final eventType = (data['event_type']?.toString() ?? '').trim();
  if (eventType != 'interaction') {
    return const <String, String>{};
  }

  final subtype = (data['subtype']?.toString() ?? '').trim();
  final interactionId = (data['interaction_id']?.toString() ?? '').trim();
  final interactionType = (data['interaction_type']?.toString() ?? '').trim();
  final variant = (data['variant']?.toString() ?? '').trim();
  final status = (data['status']?.toString() ?? '').trim();

  if ((subtype == 'hug' || subtype == 'kiss') &&
      status != 'accepted' &&
      status != 'rejected') {
    return <String, String>{
      'pending_request': subtype,
      'pending_request_id': interactionId,
      'pending_request_variant': variant,
      'last_sync_at': nowIso,
    };
  }

  if (subtype == 'accepted' ||
      subtype == 'rejected' ||
      subtype == 'declined') {
    final resolvedType =
        interactionType.isNotEmpty ? interactionType : 'hug';
    final resolvedStatus = subtype == 'accepted' ? 'accepted' : 'rejected';
    return <String, String>{
      'pending_request': '',
      'pending_request_id': '',
      'pending_request_variant': '',
      'active_moment_type': resolvedType,
      'active_moment_variant': variant,
      'active_moment_status': resolvedStatus,
      'active_moment_expires_at': expiresIso,
      'last_sync_at': nowIso,
    };
  }

  if (_warmInteractionTypes.contains(subtype)) {
    return <String, String>{
      'active_moment_type': subtype,
      'active_moment_variant': '',
      'active_moment_status': 'sent',
      'active_moment_expires_at': expiresIso,
      'last_sync_at': nowIso,
    };
  }

  return const <String, String>{};
}

/// Persists [data] updates into `home_widget` storage and triggers Android widget redraw.
Future<void> applyFcmDataToWidget(Map<String, dynamic> data) async {
  final updates = buildWidgetUpdatesFromFcmData(data);
  if (updates.isEmpty) return;

  final enriched = Map<String, String>.from(updates);
  final status = enriched['active_moment_status'] ?? '';
  if (status == 'accepted' || status == 'rejected') {
    // Response push notifications are delivered to the original requester.
    final myAvatar = (await HomeWidget.getWidgetData<String>('my_avatar_type')) ?? '';
    if (myAvatar.isNotEmpty) {
      enriched['active_moment_requester'] = myAvatar;
    }
  }

  await Future.wait(
    enriched.entries.map((e) => HomeWidget.saveWidgetData<String>(e.key, e.value)),
  );
  await Future.wait([
    HomeWidget.updateWidget(
      name: 'BetweenUsSmallWidgetProvider',
      qualifiedAndroidName:
          'com.betweenus.between_us.widget.BetweenUsSmallWidgetProvider',
      iOSName: 'BetweenUsWidget',
    ),
    HomeWidget.updateWidget(
      name: 'BetweenUsMediumWidgetProvider',
      qualifiedAndroidName:
          'com.betweenus.between_us.widget.BetweenUsMediumWidgetProvider',
      iOSName: 'BetweenUsWidget',
    ),
  ]);
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (_) {}
  try {
    await applyFcmDataToWidget(message.data);
  } catch (_) {
    // Background widget updates are best-effort; never crash the isolate.
  }
}

@pragma('vm:entry-point')
Future<void> widgetInteractivityCallback(Uri? uri) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (uri == null || uri.host != 'widget_respond') return;

  final id = (uri.queryParameters['id'] ?? '').trim();
  final statusRaw = (uri.queryParameters['status'] ?? '').trim();
  final typeRaw = (uri.queryParameters['type'] ?? '').trim();
  final variant = (uri.queryParameters['variant'] ?? '').trim();
  if (id.isEmpty) return;

  final status = switch (statusRaw) {
    'accepted' => InteractionRequestStatus.accepted,
    'rejected' => InteractionRequestStatus.rejected,
    _ => null,
  };
  if (status == null) return;

  try {
    SupabaseClient client;
    try {
      client = Supabase.instance.client;
    } catch (_) {
      EnvConfig.assertConfigured();
      await Supabase.initialize(
        url: EnvConfig.supabaseUrl,
        publishableKey: EnvConfig.supabaseAnonKey,
      );
      client = Supabase.instance.client;
    }

    await InteractionsRepository(client).respondToInteraction(
      interactionId: id,
      status: status,
    );
    await NotificationsRepository(client).dispatchPush(
      'interaction',
      subtype: status.id,
      interactionId: id,
      interactionType: typeRaw.isNotEmpty ? typeRaw : 'hug',
      variant: variant.isNotEmpty ? variant : null,
      status: status.id,
    );
  } catch (_) {
    // Non-fatal in headless worker; optimistic UI + next app foreground sync handle recovery.
  }
}
