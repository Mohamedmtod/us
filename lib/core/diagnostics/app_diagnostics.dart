import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'diagnostics_sanitizer.dart';

/// Keep in sync with `pubspec.yaml` (guarded by a unit test).
class AppInfo {
  AppInfo._();

  static const String version = '1.0.0+1';
}

/// Callback services use to report a failure without depending on Riverpod.
typedef ErrorReporter = void Function(
  String operation,
  Object error,
  StackTrace stack,
);

enum DiagSeverity { info, warning, error, fatal }

enum DiagSource {
  flutter('flutter'),
  platform('platform'),
  repository('repository'),
  ui('ui'),
  bootstrap('bootstrap'),
  auth('auth'),
  routing('routing'),
  push('push'),
  widgetSync('widget_sync'),
  lifecycle('lifecycle');

  const DiagSource(this.wire);
  final String wire;
}

/// One sanitized diagnostic event. Contains no user-entered text.
class DiagEvent {
  DiagEvent({
    required this.createdAt,
    required this.severity,
    required this.source,
    required this.operation,
    required this.errorType,
    required this.message,
    this.route,
    this.errorCode,
    this.stackTrace,
    this.platform,
    this.appVersion,
    this.locale,
    this.theme,
    Map<String, Object>? context,
    this.count = 1,
  }) : context = context ?? <String, Object>{};

  final DateTime createdAt;
  final DiagSeverity severity;
  final DiagSource source;
  final String operation;
  final String? route;
  final String errorType;
  final String? errorCode;
  final String message;
  final String? stackTrace;
  final String? platform;
  final String? appVersion;
  final String? locale;
  final String? theme;
  final Map<String, Object> context;
  int count;

  /// Same failure => same fingerprint (used for de-duplication).
  String get fingerprint {
    final head = message.length > 80 ? message.substring(0, 80) : message;
    return '$operation|$errorType|${errorCode ?? ''}|$head';
  }

  Map<String, dynamic> toJson() => {
        't': createdAt.toUtc().toIso8601String(),
        'sev': severity.name,
        'src': source.wire,
        'op': operation,
        'route': route,
        'type': errorType,
        'code': errorCode,
        'msg': message,
        'stack': stackTrace,
        'plat': platform,
        'ver': appVersion,
        'loc': locale,
        'theme': theme,
        'ctx': context,
        'n': count,
      };

  static DiagEvent? fromJson(Object? raw) {
    if (raw is! Map) return null;
    try {
      final sev = DiagSeverity.values.byName(raw['sev'] as String);
      final src = DiagSource.values
          .firstWhere((s) => s.wire == raw['src'] as String);
      return DiagEvent(
        createdAt: DateTime.parse(raw['t'] as String).toUtc(),
        severity: sev,
        source: src,
        operation: raw['op'] as String,
        route: raw['route'] as String?,
        errorType: raw['type'] as String,
        errorCode: raw['code'] as String?,
        message: raw['msg'] as String,
        stackTrace: raw['stack'] as String?,
        platform: raw['plat'] as String?,
        appVersion: raw['ver'] as String?,
        locale: raw['loc'] as String?,
        theme: raw['theme'] as String?,
        context: Map<String, Object>.from(
          (raw['ctx'] as Map?)?.cast<String, Object>() ?? const {},
        ),
        count: (raw['n'] as int?) ?? 1,
      );
    } catch (_) {
      return null;
    }
  }

  /// Parameters for `report_client_error` (no user id: derived server-side).
  Map<String, dynamic> toRpcParams() {
    final ctx = Map<String, Object>.from(context);
    if (count > 1) ctx['count'] = count;
    return {
      'p_severity': severity.name,
      'p_source': source.wire,
      'p_operation': operation,
      'p_route': route,
      'p_error_type': errorType,
      'p_error_code': errorCode,
      'p_message': message,
      'p_stack_trace': stackTrace,
      'p_platform': platform,
      'p_app_version': appVersion,
      'p_locale': locale,
      'p_theme': theme,
      'p_context': ctx,
    };
  }
}

abstract class DiagnosticsSink {
  Future<void> send(DiagEvent event);
}

abstract class DiagnosticsStore {
  Future<String?> read();
  Future<void> write(String json);
}

class SupabaseDiagnosticsSink implements DiagnosticsSink {
  SupabaseDiagnosticsSink(this._client);

  final SupabaseClient _client;

  @override
  Future<void> send(DiagEvent event) async {
    await _client.rpc('report_client_error', params: event.toRpcParams());
  }
}

/// Sink that resolves the Supabase client at send time, so events recorded
/// before (or during) bootstrap are queued and sent once a session exists.
class LazySupabaseDiagnosticsSink implements DiagnosticsSink {
  const LazySupabaseDiagnosticsSink();

  static bool hasSession() {
    try {
      return Supabase.instance.client.auth.currentSession != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> send(DiagEvent event) async {
    await Supabase.instance.client
        .rpc('report_client_error', params: event.toRpcParams());
  }
}

class PrefsDiagnosticsStore implements DiagnosticsStore {
  static const key = 'between_us_diag_queue';

  @override
  Future<String?> read() async =>
      (await SharedPreferences.getInstance()).getString(key);

  @override
  Future<void> write(String json) async {
    await (await SharedPreferences.getInstance()).setString(key, json);
  }
}

/// Central, privacy-safe error reporting (ADR-ENV-14).
///
/// Guarantees:
/// * never throws and never blocks the caller (all work is guarded);
/// * every text field is sanitized and size-bounded before it is queued;
/// * events are queued locally (max [maxQueue], [ttl]) while offline or before
///   sign-in, and flushed in order once [canSend] is true.
class AppDiagnostics {
  AppDiagnostics({
    required this.sink,
    required this.store,
    required this.canSend,
    DateTime Function()? now,
    this.maxQueue = 50,
    this.ttl = const Duration(days: 7),
    this.dedupeWindow = const Duration(minutes: 5),
  }) : _now = now ?? DateTime.now;

  final DiagnosticsSink sink;
  final DiagnosticsStore store;
  final bool Function() canSend;
  final DateTime Function() _now;
  final int maxQueue;
  final Duration ttl;
  final Duration dedupeWindow;

  /// Updated by the app shell; read when an event is recorded.
  String? localeCode;
  String? themeName;
  String? Function()? routeGetter;
  String? platformName;

  List<DiagEvent>? _queue;
  final Map<String, DateTime> _seen = {};
  Future<void>? _flushFuture;
  bool _needsPersist = false;

  int get queuedCount => _queue?.length ?? 0;

  Future<List<DiagEvent>> _load() async {
    final existing = _queue;
    if (existing != null) return existing;
    final loaded = <DiagEvent>[];
    try {
      final raw = await store.read();
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          for (final item in decoded) {
            final e = DiagEvent.fromJson(item);
            if (e != null) loaded.add(e);
          }
        }
      }
    } catch (_) {
      // Corrupt/unavailable storage: start with an empty queue.
    }
    _queue = loaded;
    if (_purgeExpired() > 0) _needsPersist = true;
    return loaded;
  }

  /// Drops expired / excess events. Returns how many were removed.
  int _purgeExpired() {
    final q = _queue;
    if (q == null) return 0;
    final before = q.length;
    final cutoff = _now().toUtc().subtract(ttl);
    q.removeWhere((e) => e.createdAt.isBefore(cutoff));
    while (q.length > maxQueue) {
      q.removeAt(0); // drop oldest
    }
    return before - q.length;
  }

  Future<void> _persist() async {
    try {
      final q = _queue ?? const <DiagEvent>[];
      await store.write(jsonEncode(q.map((e) => e.toJson()).toList()));
      _needsPersist = false;
    } catch (_) {}
  }

  /// Records an event. Safe to call from anywhere; never throws.
  Future<void> record({
    required DiagSeverity severity,
    required DiagSource source,
    required String operation,
    Object? error,
    StackTrace? stack,
    String? errorCode,
    String? message,
    Map<String, Object?>? context,
  }) async {
    try {
      final now = _now().toUtc();
      final event = DiagEvent(
        createdAt: now,
        severity: severity,
        source: source,
        operation: DiagnosticsSanitizer.identifier(operation, maxLength: 80),
        route: _safeRoute(),
        errorType: DiagnosticsSanitizer.sanitize(
          error == null ? 'Event' : error.runtimeType.toString(),
          maxLength: 120,
        ),
        errorCode: errorCode == null
            ? null
            : DiagnosticsSanitizer.sanitize(errorCode, maxLength: 60),
        message: DiagnosticsSanitizer.sanitize(
          message ?? (error?.toString() ?? 'no message'),
        ),
        stackTrace: DiagnosticsSanitizer.sanitizeStack(stack),
        platform: platformName ?? defaultTargetPlatform.name,
        appVersion: AppInfo.version,
        locale: localeCode,
        theme: themeName,
        context: DiagnosticsSanitizer.allowlistContext(context),
      );

      final queue = await _load();

      // De-duplicate repeats inside the window.
      final fp = event.fingerprint;
      final first = _seen[fp];
      if (first != null && now.difference(first) < dedupeWindow) {
        final queued = queue.where((e) => e.fingerprint == fp).toList();
        if (queued.isNotEmpty) {
          queued.last.count++;
          await _persist();
        }
        return; // already sent (or counted): do not re-report
      }
      _seen[fp] = now;
      if (_seen.length > 200) {
        _seen.removeWhere((_, t) => now.difference(t) >= dedupeWindow);
      }

      queue.add(event);
      _purgeExpired();
      await _persist();

      if (_canSendSafe()) unawaited(flush());
    } catch (_) {
      // Diagnostics must never affect the user-facing flow.
    }
  }

  bool _canSendSafe() {
    try {
      return canSend();
    } catch (_) {
      return false;
    }
  }

  String? _safeRoute() {
    try {
      final r = routeGetter?.call();
      return r == null ? null : DiagnosticsSanitizer.identifier(r, maxLength: 120);
    } catch (_) {
      return null;
    }
  }

  /// Sends queued events in order while a valid session exists. Stops at the
  /// first failure and keeps the remainder queued. Never throws.
  Future<void> flush() {
    final running = _flushFuture;
    if (running != null) {
      // Wait for the in-flight flush, then drain anything added meanwhile.
      return running.then((_) => flush());
    }
    final f = _doFlush();
    _flushFuture = f;
    return f.whenComplete(() {
      if (identical(_flushFuture, f)) _flushFuture = null;
    });
  }

  Future<void> _doFlush() async {
    try {
      final queue = await _load();
      var dirty = _purgeExpired() > 0 || _needsPersist;
      var sent = 0;
      while (queue.isNotEmpty && _canSendSafe()) {
        final head = queue.first;
        try {
          await sink.send(head);
        } catch (_) {
          break; // offline/server error: retry on the next flush
        }
        if (queue.isNotEmpty && identical(queue.first, head)) {
          queue.removeAt(0);
        }
        sent++;
      }
      dirty = dirty || sent > 0;
      if (dirty) await _persist();
    } catch (_) {
      // Never throws: the queue is retried on the next trigger.
    }
  }

  Future<void> recordFlutterError(FlutterErrorDetails details) {
    return record(
      severity: DiagSeverity.fatal,
      source: DiagSource.flutter,
      operation: details.library ?? 'flutter.framework',
      error: details.exception,
      stack: details.stack,
    );
  }

  Future<void> recordPlatformError(Object error, StackTrace stack) {
    return record(
      severity: DiagSeverity.fatal,
      source: DiagSource.platform,
      operation: 'platform.dispatcher',
      error: error,
      stack: stack,
    );
  }
}
