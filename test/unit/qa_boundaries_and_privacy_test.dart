import 'dart:async';
import 'dart:io';

import 'package:between_us/core/constants/activity_ids.dart';
import 'package:between_us/core/constants/availability_ids.dart';
import 'package:between_us/core/constants/mood_ids.dart';
import 'package:between_us/core/constants/quick_presets.dart';
import 'package:between_us/core/diagnostics/diagnostics_sanitizer.dart';
import 'package:between_us/core/errors/error_messages.dart';
import 'package:between_us/core/errors/exceptions.dart';
import 'package:between_us/core/localization/l10n/app_localizations_ar.dart';
import 'package:between_us/core/localization/l10n/app_localizations_en.dart';
import 'package:between_us/core/utils/expiration_helper.dart';
import 'package:between_us/data/models/message_model.dart';
import 'package:between_us/data/models/sweet_jar_note_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/qa_fixtures.dart';

void main() {
  final l10nAr = AppLocalizationsAr();
  final l10nEn = AppLocalizationsEn();

  group('Text boundaries (0 / 1 / 200 / 201 chars)', () {
    bool isValidNote(String raw, {required int maxChars}) {
      final trimmed = raw.trim();
      return trimmed.isNotEmpty && trimmed.length <= maxChars;
    }

    test('LittleNote and SweetJarNote enforce 200-char limit consistently', () {
      expect(LittleNote.maxChars, 200);
      expect(SweetJarNote.maxChars, 200);

      expect(isValidNote('', maxChars: LittleNote.maxChars), isFalse);
      expect(isValidNote('   \n\t  ', maxChars: LittleNote.maxChars), isFalse);
      expect(isValidNote('أ', maxChars: LittleNote.maxChars), isTrue);
      expect(isValidNote('م' * 200, maxChars: LittleNote.maxChars), isTrue);
      expect(isValidNote('م' * 201, maxChars: LittleNote.maxChars), isFalse);
      expect(isValidNote('S' * 200, maxChars: SweetJarNote.maxChars), isTrue);
      expect(isValidNote('S' * 201, maxChars: SweetJarNote.maxChars), isFalse);
    });
  });

  group('Status expiration & independent dimensions', () {
    test('all 8 ActivityId values compute expected expiration with FakeClock', () {
      final clock = FakeClock(DateTime.utc(2026, 12, 20, 9, 0));
      for (final activity in ActivityId.values) {
        final exp = ExpirationHelper.computeExpiresAt(activity, now: clock());
        if (activity.defaultExpiry == null) {
          expect(exp, isNull, reason: '${activity.id} should not expire');
        } else {
          expect(exp, clock().add(activity.defaultExpiry!));
        }
      }
    });

    test('activity expiration reverts to relaxing without altering mood or availability', () {
      final clock = FakeClock(DateTime.utc(2026, 12, 20, 12, 0));
      final exp = ExpirationHelper.computeExpiresAt(
        ActivityId.studying,
        now: clock(),
      );
      final status = QaFixtures.sampleStatus(
        activity: ActivityId.studying,
        mood: MoodId.missingYou,
        availability: AvailabilityId.canCall,
        expiresAt: exp,
      );

      expect(status.effectiveActivityAt(clock()), ActivityId.studying);
      clock.advance(ActivityId.studying.defaultExpiry! + const Duration(seconds: 1));
      expect(status.effectiveActivityAt(clock()), ActivityId.relaxing);
      // Mood and availability remain untouched.
      expect(status.moodId, MoodId.missingYou);
      expect(status.availabilityId, AvailabilityId.canCall);
    });

    test('partial copyWith preserves untouched dimensions & quick presets map cleanly', () {
      final base = QaFixtures.sampleStatus(
        activity: ActivityId.coding,
        mood: MoodId.calm,
        availability: AvailabilityId.canCall,
      );
      final moodOnly = base.copyWith(moodId: MoodId.happy);
      expect(moodOnly.activityId, ActivityId.coding);
      expect(moodOnly.availabilityId, AvailabilityId.canCall);
      expect(moodOnly.moodId, MoodId.happy);

      for (final preset in QuickPresetId.values) {
        expect(ActivityId.values, contains(preset.activity));
        expect(MoodId.values, contains(preset.mood));
        expect(AvailabilityId.values, contains(preset.availability));
      }
    });
  });

  group('DiagnosticsSanitizer privacy guarantees (ADR-ENV-14)', () {
    test('redacts emails, JWTs, FCM tokens, invite codes, URL queries, and secrets', () {
      const sampleEmail = 'tasbeeh.private@example.com';
      const sampleJwt =
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTYifQ.sig12345';
      const sampleFcm = 'c8F2x9K1mP0qR4sT6uV8wX2yZ4aB6cD8eF0gH2iJ4kL6';
      const sampleInvite = 'AB23CD45';
      const samplePass = 'superSecretPass99';
      const raw = 'Failed for $sampleEmail token=$sampleJwt '
          'https://fpebzeokqccvtftqxzrq.supabase.co/rest/v1/messages?apikey=secretKey99 '
          'fcm=$sampleFcm code=$sampleInvite password=$samplePass '
          'Key (invite_code)=($sampleInvite) phone=01012345678';

      final clean = DiagnosticsSanitizer.sanitize(raw);
      expectSanitized(
        clean,
        forbidden: [
          sampleEmail,
          sampleJwt,
          sampleFcm,
          sampleInvite,
          samplePass,
          'secretKey99',
          '01012345678',
        ],
      );
    });

    test('allowlistContext drops personal & message keys', () {
      final filtered = DiagnosticsSanitizer.allowlistContext({
        'attempt': 2,
        'http_status': 503,
        'email': 'secret@example.com',
        'note_text': 'my private note',
        'invite_code': 'AB23CD45',
        'password': 'nope',
      });
      expect(filtered.keys, unorderedEquals(['attempt', 'http_status']));
    });
  });

  group('localizedErrorMessage safety (AR & EN, no backend leaks)', () {
    final errors = <Object>[
      TimeoutException('timed out'),
      const SocketException('Failed host lookup: supabase.co'),
      const FormatException('Unexpected character in JSON response'),
      const PostgrestException(message: 'new row violates row-level security policy'),
      AuthException('Invalid login credentials'),
      AuthException('Email not confirmed'),
      AuthException('User already registered'),
      CoupleException('Invite code has expired'),
      CoupleException('Cannot redeem your own invite code'),
      CoupleException('This couple already has two members'),
      RLSException('unauthorized access to row'),
    ];

    test('never leaks raw backend text for boy or girl in AR and EN', () {
      for (final err in errors) {
        final arBoy = localizedErrorMessage(l10nAr, err, isGirl: false);
        final arGirl = localizedErrorMessage(l10nAr, err, isGirl: true);
        final enBoy = localizedErrorMessage(l10nEn, err, isGirl: false);
        expect(arBoy.trim(), isNotEmpty);
        expect(arGirl.trim(), isNotEmpty);
        expect(enBoy.trim(), isNotEmpty);
        expectNoRawBackendLeak(arBoy);
        expectNoRawBackendLeak(arGirl);
        expectNoRawBackendLeak(enBoy);
      }
    });
  });

  group('QaCleanupRegistry LIFO error reporting', () {
    test('runs every cleanup callback even when one throws', () async {
      final order = <String>[];
      final registry = QaCleanupRegistry()
        ..register('first', () async => order.add('first'))
        ..register('boom', () async {
          order.add('boom');
          throw Exception('network blip');
        })
        ..register('last', () async => order.add('last'));

      await expectLater(
        registry.runAll(),
        throwsA(isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('boom: Exception: network blip'),
        )),
      );
      expect(order, ['last', 'boom', 'first']);
    });
  });
}
