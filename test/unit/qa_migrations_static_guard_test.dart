import 'dart:io';

import 'package:between_us/providers/theme_mode_provider.dart';
import 'package:flutter_test/flutter_test.dart';

/// Zero-Docker static contract guard for Supabase migrations and Edge Functions.
/// Runs inside the fast unit suite in <1s without Docker or Deno.
void main() {
  late String allSql;

  setUpAll(() {
    final files = Directory('supabase/migrations')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.sql'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    expect(files, isNotEmpty, reason: 'No SQL migrations found');
    allSql = files.map((f) => f.readAsStringSync()).join('\n\n');
  });

  group('Zero-Docker Supabase migration & RLS guards', () {
    const expectedTables = [
      'profiles',
      'couples',
      'user_statuses',
      'messages',
      'interactions',
      'sweet_jar_notes',
      'notification_preferences',
      'device_tokens',
      'app_error_logs',
    ];

    test('every public table enables Row Level Security', () {
      final lower = allSql.toLowerCase();
      for (final table in expectedTables) {
        final pattern = RegExp(
          'alter\\s+table\\s+(?:public\\.)?$table\\s+enable\\s+row\\s+level\\s+security',
        );
        expect(
          pattern.hasMatch(lower),
          isTrue,
          reason: 'Missing ENABLE ROW LEVEL SECURITY for table $table',
        );
      }
    });

    test('app_error_logs has zero direct client CREATE POLICY statements', () {
      final lower = allSql.toLowerCase();
      final policyPattern = RegExp(
        r'create\s+policy\s+[^;]+\bon\s+(?:public\.)?app_error_logs\b',
      );
      expect(
        policyPattern.hasMatch(lower),
        isFalse,
        reason: 'app_error_logs must remain write-only via SECURITY DEFINER RPC',
      );
    });

    test('all 5 required SECURITY DEFINER RPCs exist in migrations', () {
      final lower = allSql.toLowerCase();
      const expectedRpcs = [
        'create_couple',
        'redeem_invite_code',
        'unpair_couple',
        'delete_user_account',
        'report_client_error',
      ];
      for (final rpc in expectedRpcs) {
        final pattern = RegExp(
          'create\\s+(?:or\\s+replace\\s+)?function\\s+(?:public\\.)?$rpc\\s*\\(',
        );
        expect(
          pattern.hasMatch(lower),
          isTrue,
          reason: 'Missing RPC definition for public.$rpc',
        );
      }
    });

    test('can_call availability and interaction request lifecycle columns exist', () {
      final lower = allSql.toLowerCase();
      expect(lower, contains("'can_call'"));
      expect(lower, contains('responded_at'));
      expect(lower, contains('expires_at'));
      expect(lower, contains('variant'));
    });

    test('all 11 theme diagnostics codes fit app_error_logs char_length <= 10', () {
      expect(AppThemePreset.values.length, 11);
      for (final preset in AppThemePreset.values) {
        expect(
          preset.diagnosticsCode.length,
          lessThanOrEqualTo(10),
          reason: '${preset.id} code=${preset.diagnosticsCode}',
        );
      }
    });
  });

  group('Zero-Docker push-dispatch Edge Function guards', () {
    late String source;

    setUpAll(() {
      source = File('supabase/functions/push-dispatch/index.ts')
          .readAsStringSync();
    });

    test('handles CORS preflight OPTIONS requests', () {
      expect(source, contains('Access-Control-Allow-Origin'));
      expect(source, contains('OPTIONS'));
    });

    test('checks notification preferences and device tokens before sending', () {
      expect(source, contains('notification_preferences'));
      expect(source, contains('device_tokens'));
    });

    test('keeps push copy lock-screen safe (never leaks raw private note text)', () {
      expect(source, contains('warmFirstPersonCopy'));
      expect(source.contains('latest_note_text'), isFalse);
    });
  });
}
