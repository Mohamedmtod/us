import 'dart:convert';
import 'dart:io';

import 'package:between_us/core/diagnostics/app_diagnostics.dart';
import 'package:between_us/core/diagnostics/diagnostics_sanitizer.dart';
import 'package:between_us/providers/diagnostics_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemStore implements DiagnosticsStore {
  String? value;
  bool failRead = false;
  bool failWrite = false;

  @override
  Future<String?> read() async {
    if (failRead) throw Exception('read failed');
    return value;
  }

  @override
  Future<void> write(String json) async {
    if (failWrite) throw Exception('write failed');
    value = json;
  }
}

class _MemSink implements DiagnosticsSink {
  final List<DiagEvent> sent = [];
  int failAfter = -1; // fail once `sent.length` reaches this (-1 = never)
  bool alwaysFail = false;

  @override
  Future<void> send(DiagEvent event) async {
    if (alwaysFail || (failAfter >= 0 && sent.length >= failAfter)) {
      throw Exception('offline');
    }
    sent.add(event);
  }
}

class _Clock {
  DateTime now = DateTime.utc(2026, 12, 2, 12);
  DateTime call() => now;
  void advance(Duration d) => now = now.add(d);
}

AppDiagnostics _make({
  required _MemSink sink,
  required _MemStore store,
  bool Function()? canSend,
  _Clock? clock,
  int maxQueue = 50,
}) =>
    AppDiagnostics(
      sink: sink,
      store: store,
      canSend: canSend ?? () => false,
      now: clock?.call,
      maxQueue: maxQueue,
    );

Future<void> _rec(
  AppDiagnostics d,
  String op, {
  Object? error,
  StackTrace? stack,
  Map<String, Object?>? context,
  DiagSeverity severity = DiagSeverity.error,
}) =>
    d.record(
      severity: severity,
      source: DiagSource.repository,
      operation: op,
      error: error ?? Exception('boom $op'),
      stack: stack,
      context: context,
    );

void main() {
  group('DiagnosticsSanitizer', () {
    String s(String x) => DiagnosticsSanitizer.sanitize(x);

    test('removes e-mails, JWTs, bearer headers and secret assignments', () {
      expect(s('user a.b+c@example.com failed'), 'user <email> failed');
      expect(
        s('token eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.abc-DEF_123 bad'),
        isNot(contains('eyJ')),
      );
      expect(s('Authorization: Bearer abc.def.ghi'), contains('<redacted>'));
      expect(s('password=hunter2 failed'), 'password=<redacted> failed');
      expect(s('access_token: sk_live_abc'), contains('<redacted>'));
    });

    test('removes uuids, invite codes, long tokens, urls queries and numbers',
        () {
      expect(s('row 123e4567-e89b-12d3-a456-426614174000 missing'),
          'row <uuid> missing');
      expect(s('invalid code K77T6KYL'), 'invalid code <code>');
      final fcm = 'fw6GBo${'A' * 40}:APA91b${'z' * 80}';
      expect(s('registration $fcm failed'), 'registration <token> failed');
      expect(s('GET https://x.supabase.co/rest/v1/t?apikey=SECRET&q=1 ok'),
          'GET https://x.supabase.co/rest/v1/t?<query> ok');
      expect(s('call 01012345678 now'), 'call <num> now');
    });

    test('removes values echoed by Postgres (e.g. user text in details)', () {
      const msg =
          'duplicate key value violates unique constraint. Key (content)=(وحشتني جدًا ❤️) already exists';
      final out = s(msg);
      expect(out, contains('=(<value>)'));
      expect(out, isNot(contains('وحشتني')));
    });

    test('keeps ordinary, non-sensitive messages readable', () {
      expect(s('Invalid login credentials'), 'Invalid login credentials');
      expect(s('SocketException: Failed host lookup'),
          'SocketException: Failed host lookup');
    });

    test('bounds message, stack and context sizes', () {
      expect(DiagnosticsSanitizer.sanitize('x' * 5000).length, lessThanOrEqualTo(500));
      final stack = StackTrace.fromString(
        List.generate(500, (i) => '#$i      main (package:between_us/a.dart:$i:1)').join('\n'),
      );
      final out = DiagnosticsSanitizer.sanitizeStack(stack)!;
      expect(out.split('\n').length, lessThanOrEqualTo(40));
      expect(out.length, lessThanOrEqualTo(4000));
      final ctx = DiagnosticsSanitizer.allowlistContext({'feature': 'y' * 500});
      expect((ctx['feature'] as String).length, lessThanOrEqualTo(100));
    });

    test('operation names and routes stay readable (identifiers, not free text)',
        () {
      expect(
        DiagnosticsSanitizer.identifier('push.register_token.upsertDeviceToken'),
        'push.register_token.upsertDeviceToken',
      );
      expect(DiagnosticsSanitizer.identifier('/pairing/create'), '/pairing/create');
      expect(
        DiagnosticsSanitizer.identifier(
          '/interaction_detail/123e4567-e89b-12d3-a456-426614174000',
        ),
        '/interaction_detail/:id',
      );
      // Free text smuggled into an operation name cannot survive.
      expect(
        DiagnosticsSanitizer.identifier('save note: وحشتني @a.com'),
        isNot(contains(' ')),
      );
      expect(DiagnosticsSanitizer.identifier('o' * 500).length, lessThanOrEqualTo(80));
    });

    test('context allowlist drops anything that could hold user text', () {
      final ctx = DiagnosticsSanitizer.allowlistContext({
        'attempt': 2,
        'connectivity': 'offline',
        'retry': true,
        'note': 'سر',
        'content': 'hello my love',
        'email': 'a@b.com',
        'invite_code': 'K77T6KYL',
        'display_name': 'Tasbeeh',
        'nested': {'feature': 'x'},
        'feature': {'a': 1},
      });
      expect(ctx.keys.toSet(), {'attempt', 'connectivity', 'retry'});
    });
  });

  group('no-secret guarantee (serialized RPC payload)', () {
    test('secrets in messages and stack traces never reach the payload',
        () async {
      const secrets = [
        'hunter2-Password!',
        'tasbeeh.private@gmail.com',
        'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.signature_part_123',
        'K77T6KYL',
        '123e4567-e89b-12d3-a456-426614174000',
      ];
      final fcm = 'fw6GBo${'A' * 40}:APA91b${'z' * 80}';
      final store = _MemStore();
      final d = _make(sink: _MemSink(), store: store);
      await _rec(
        d,
        'test.secrets',
        error: Exception(
          'failed for ${secrets[1]} password=${secrets[0]} jwt ${secrets[2]} '
          'code ${secrets[3]} id ${secrets[4]} token $fcm '
          'Key (content)=(my private love note)',
        ),
        stack: StackTrace.fromString(
          '#0 f (package:x/a.dart:1:1) user ${secrets[1]} ${secrets[2]} $fcm',
        ),
        context: {'feature': secrets[1], 'attempt': 1},
      );
      await d.flush();
      final stored = store.value!;
      for (final secret in [...secrets, fcm, 'my private love note']) {
        expect(stored, isNot(contains(secret)), reason: secret);
      }
    });

    test('stored/transmitted event has a fixed, content-free field set', () async {
      final store = _MemStore();
      final d = _make(sink: _MemSink(), store: store);
      await _rec(d, 'test.shape');
      final event = DiagEvent.fromJson(
        (jsonDecode(store.value!) as List).first,
      )!;
      expect(
        event.toRpcParams().keys.toSet(),
        {
          'p_severity', 'p_source', 'p_operation', 'p_route', 'p_error_type',
          'p_error_code', 'p_message', 'p_stack_trace', 'p_platform',
          'p_app_version', 'p_locale', 'p_theme', 'p_context',
        },
      );
      expect(event.toRpcParams().keys.any((k) => k.contains('user')), isFalse,
          reason: 'user id is derived server-side from auth.uid()');
    });
  });

  group('queue, flush and de-duplication', () {
    test('queue is capped at 50 and drops the oldest first', () async {
      final store = _MemStore();
      final d = _make(sink: _MemSink(), store: store);
      for (var i = 0; i < 60; i++) {
        await _rec(d, 'op.$i');
      }
      final list = (jsonDecode(store.value!) as List).cast<Map>();
      expect(list.length, 50);
      expect(list.first['op'], 'op.10');
      expect(list.last['op'], 'op.59');
    });

    test('events older than 7 days are purged', () async {
      final clock = _Clock();
      final store = _MemStore();
      final d = _make(sink: _MemSink(), store: store, clock: clock);
      await _rec(d, 'old');
      clock.advance(const Duration(days: 8));
      await _rec(d, 'fresh');
      final ops =
          (jsonDecode(store.value!) as List).map((e) => (e as Map)['op']).toList();
      expect(ops, ['fresh']);

      // Also purged when a new process loads the persisted queue.
      clock.advance(const Duration(days: 8));
      final d2 = _make(sink: _MemSink(), store: store, clock: clock);
      await d2.flush();
      expect(jsonDecode(store.value!) as List, isEmpty);
    });

    test('queue survives restart and flushes in order once signed in', () async {
      final sink = _MemSink();
      final store = _MemStore();
      var signedIn = false;
      final d = _make(sink: sink, store: store, canSend: () => signedIn);
      await _rec(d, 'first');
      await _rec(d, 'second');
      expect(sink.sent, isEmpty, reason: 'pre-auth events stay queued');

      // New process, still signed out: nothing is sent.
      final d2 = _make(sink: sink, store: store, canSend: () => signedIn);
      await d2.flush();
      expect(sink.sent, isEmpty);

      signedIn = true;
      await d2.flush();
      expect(sink.sent.map((e) => e.operation), ['first', 'second']);
      expect(jsonDecode(store.value!) as List, isEmpty);
    });

    test('flush stops at the first failure and keeps the rest queued', () async {
      final sink = _MemSink()..failAfter = 1;
      final store = _MemStore();
      final d = _make(sink: sink, store: store, canSend: () => true);
      await _rec(d, 'a');
      await _rec(d, 'b');
      await _rec(d, 'c');
      await d.flush();
      expect(sink.sent.map((e) => e.operation), ['a']);
      expect((jsonDecode(store.value!) as List).length, 2);

      sink.failAfter = -1;
      await d.flush();
      expect(sink.sent.map((e) => e.operation), ['a', 'b', 'c']);
      expect(jsonDecode(store.value!) as List, isEmpty);
    });

    test('repeats inside the window are counted, not re-queued', () async {
      final clock = _Clock();
      final store = _MemStore();
      final d = _make(sink: _MemSink(), store: store, clock: clock);
      for (var i = 0; i < 5; i++) {
        await _rec(d, 'status.sync', error: Exception('offline'));
        clock.advance(const Duration(seconds: 20));
      }
      final list = (jsonDecode(store.value!) as List).cast<Map>();
      expect(list.length, 1);
      expect(list.single['n'], 5);

      clock.advance(const Duration(minutes: 6));
      await _rec(d, 'status.sync', error: Exception('offline'));
      expect((jsonDecode(store.value!) as List).length, 2);
    });

    test('count is transmitted as allowlisted context', () async {
      final sink = _MemSink();
      final clock = _Clock();
      final d = _make(sink: sink, store: _MemStore(), clock: clock);
      for (var i = 0; i < 3; i++) {
        await _rec(d, 'dup', error: Exception('same'));
      }
      var ok = true;
      final d2 = AppDiagnostics(
        sink: sink,
        store: (d.store as _MemStore),
        canSend: () => ok,
        now: clock.call,
      );
      await d2.flush();
      expect(sink.sent.single.toRpcParams()['p_context'], containsPair('count', 3));
      ok = false;
    });

    test('already-sent repeats are dropped, not re-reported', () async {
      final sink = _MemSink();
      final clock = _Clock();
      final d = _make(sink: sink, store: _MemStore(), canSend: () => true, clock: clock);
      await _rec(d, 'loop', error: Exception('x'));
      await d.flush();
      expect(sink.sent.length, 1);
      await _rec(d, 'loop', error: Exception('x'));
      await d.flush();
      expect(sink.sent.length, 1, reason: 'no error loops flooding the server');
    });
  });

  group('never blocks or breaks the caller', () {
    test('storage, sink, session check and route getter can all fail', () async {
      final store = _MemStore()
        ..failRead = true
        ..failWrite = true;
      final sink = _MemSink()..alwaysFail = true;
      final d = AppDiagnostics(
        sink: sink,
        store: store,
        canSend: () => throw StateError('no client'),
      )..routeGetter = () => throw StateError('no router');

      await expectLater(_rec(d, 'x'), completes);
      await expectLater(d.flush(), completes);
      await expectLater(
        d.recordFlutterError(FlutterErrorDetails(exception: Exception('f'))),
        completes,
      );
    });

    test('ref.reportError is a safe no-op when diagnostics are unavailable', () {
      final container = ProviderContainer(
        overrides: [
          appDiagnosticsProvider.overrideWith((ref) => throw StateError('no supabase')),
        ],
      );
      addTearDown(container.dispose);
      final probe = Provider<int>((ref) {
        ref.reportError('x', Exception('boom'));
        return 7;
      });
      expect(container.read(probe), 7);
    });

    test('global hooks record fatal framework/platform errors', () async {
      final store = _MemStore();
      final d = _make(sink: _MemSink(), store: store);
      await d.recordFlutterError(
        FlutterErrorDetails(
          exception: Exception('render overflow'),
          library: 'rendering library',
          stack: StackTrace.current,
        ),
      );
      await d.recordPlatformError(StateError('async'), StackTrace.current);
      final list = (jsonDecode(store.value!) as List).cast<Map>();
      expect(list.map((e) => e['src']), ['flutter', 'platform']);
      expect(list.every((e) => e['sev'] == 'fatal'), isTrue);
    });
  });

  test('AppInfo.version matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final v = RegExp(r'^version:\s*(\S+)', multiLine: true)
        .firstMatch(pubspec)!
        .group(1);
    expect(AppInfo.version, v);
  });

  test('corrupt persisted entries are ignored', () async {
    final store = _MemStore()..value = '[{"bad": true}, 5, null]';
    final d = _make(sink: _MemSink(), store: store);
    await _rec(d, 'after.corrupt');
    expect((jsonDecode(store.value!) as List).length, 1);
  });
}
