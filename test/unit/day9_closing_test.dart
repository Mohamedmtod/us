import 'dart:async';
import 'dart:io';

import 'package:between_us/core/errors/error_messages.dart';
import 'package:between_us/core/errors/exceptions.dart';
import 'package:between_us/core/localization/l10n/app_localizations_ar.dart';
import 'package:between_us/core/localization/l10n/app_localizations_en.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/providers/theme_mode_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('localizedErrorMessage', () {
    final en = AppLocalizationsEn();
    final ar = AppLocalizationsAr();

    test('maps known backend messages to localized copy (en + ar)', () {
      final cases = <String, (String Function(dynamic), Object)>{
        'invite invalid': (
          (l) => l.errorInviteInvalid as String,
          CoupleException('Invalid or already used invite code'),
        ),
        'invite expired': (
          (l) => l.errorInviteExpired as String,
          CoupleException('Invite code has expired'),
        ),
        'own code': (
          (l) => l.errorInviteOwn as String,
          CoupleException('You cannot redeem your own invite code'),
        ),
        'already paired': (
          (l) => l.errorAlreadyPaired as String,
          CoupleException('User is already part of an active couple'),
        ),
        'bad credentials': (
          (l) => l.errorInvalidCredentials as String,
          AuthFailureException('Invalid login credentials'),
        ),
        'email taken': (
          (l) => l.errorEmailTaken as String,
          AuthFailureException('User already registered'),
        ),
        'session': (
          (l) => l.errorSessionExpired as String,
          CoupleException('Not signed in'),
        ),
      };

      for (final entry in cases.entries) {
        final getter = entry.value.$1;
        final error = entry.value.$2;
        expect(
          localizedErrorMessage(en, error),
          getter(en),
          reason: '${entry.key} (en)',
        );
        expect(
          localizedErrorMessage(ar, error),
          getter(ar),
          reason: '${entry.key} (ar)',
        );
      }
    });

    test('network-ish errors become the gentle offline message', () {
      expect(
        localizedErrorMessage(en, TimeoutException('x')),
        en.error_offline,
      );
      expect(
        localizedErrorMessage(
          ar,
          Exception('ClientException: Failed host lookup: supabase.co'),
        ),
        ar.error_offline,
      );
    });

    test('rate limit uses the caller-specific copy', () {
      expect(
        localizedErrorMessage(
          en,
          CoupleException('Rate limit: please wait 10 seconds'),
          rateLimitMessage: en.notesRateLimitError,
        ),
        en.notesRateLimitError,
      );
    });

    test('unknown errors never leak raw exception text', () {
      const raw = 'PostgrestException(code: 42P01, relation "x" missing)';
      final msgEn = localizedErrorMessage(en, Exception(raw));
      final msgAr = localizedErrorMessage(ar, Exception(raw));
      expect(msgEn, en.error_sync_failed);
      expect(msgAr, ar.error_sync_failed);
      expect(msgEn.contains('Postgrest'), isFalse);
      expect(msgAr.contains('Postgrest'), isFalse);
    });
  });

  group('Arabic relative-time plurals', () {
    final ar = AppLocalizationsAr();
    final en = AppLocalizationsEn();

    test('minutes use correct Arabic number agreement', () {
      expect(ar.time_minutes_ago(1), 'من دقيقة');
      expect(ar.time_minutes_ago(2), 'من دقيقتين');
      expect(ar.time_minutes_ago(5), 'من 5 دقايق');
      expect(ar.time_minutes_ago(10), 'من 10 دقايق');
      expect(ar.time_minutes_ago(15), 'من 15 دقيقة');
      expect(ar.time_minutes_ago(59), 'من 59 دقيقة');
    });

    test('hours use correct Arabic number agreement', () {
      expect(ar.time_hours_ago(1), 'من ساعة');
      expect(ar.time_hours_ago(2), 'من ساعتين');
      expect(ar.time_hours_ago(3), 'من 3 ساعات');
      expect(ar.time_hours_ago(6), 'من 6 ساعات');
    });

    test('English stays compact', () {
      expect(en.time_minutes_ago(5), '5m ago');
      expect(en.time_hours_ago(3), '3h ago');
    });
  });

  group('Theme persistence', () {
    test('defaults to dark, saves light, and reloads it after restart',
        () async {
      SharedPreferences.setMockInitialValues({});
      expect(await ThemeModeNotifier.load(), ThemeMode.dark);

      final notifier = ThemeModeNotifier();
      await notifier.setMode(ThemeMode.light);
      expect(notifier.state, ThemeMode.light);

      // "Restart": a fresh load reads the persisted value.
      expect(await ThemeModeNotifier.load(), ThemeMode.light);

      await notifier.setMode(ThemeMode.dark);
      expect(await ThemeModeNotifier.load(), ThemeMode.dark);
    });

    test('unknown stored value falls back to dark', () async {
      SharedPreferences.setMockInitialValues({
        ThemeModeNotifier.prefsKey: 'system',
      });
      expect(await ThemeModeNotifier.load(), ThemeMode.dark);
    });
  });

  group('Bundled Tajawal font', () {
    test('pubspec declares Tajawal and the font + license files exist', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec.contains('family: Tajawal'), isTrue);
      for (final f in const [
        'Tajawal-Regular.ttf',
        'Tajawal-Medium.ttf',
        'Tajawal-Bold.ttf',
      ]) {
        expect(pubspec.contains('assets/fonts/$f'), isTrue, reason: f);
        final file = File('assets/fonts/$f');
        expect(file.existsSync(), isTrue, reason: f);
        // TrueType magic number 0x00010000.
        expect(file.readAsBytesSync().sublist(0, 4), [0, 1, 0, 0], reason: f);
      }
      expect(File('assets/fonts/OFL-Tajawal.txt').existsSync(), isTrue);
    });

    test('Arabic locale gets Tajawal in both themes; English does not', () {
      expect(AppTheme.fontFamilyFor(const Locale('ar')), 'Tajawal');
      expect(AppTheme.fontFamilyFor(const Locale('en')), isNull);
      for (final theme in [
        AppTheme.dark(fontFamily: 'Tajawal'),
        AppTheme.light(fontFamily: 'Tajawal'),
      ]) {
        expect(theme.textTheme.bodyMedium?.fontFamily, 'Tajawal');
      }
    });
  });
}
