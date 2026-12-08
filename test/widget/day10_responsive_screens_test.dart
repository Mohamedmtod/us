import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/data/models/couple_model.dart';
import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/features/authentication/presentation/login_screen.dart';
import 'package:between_us/features/authentication/presentation/signup_screen.dart';
import 'package:between_us/features/authentication/presentation/splash_screen.dart';
import 'package:between_us/features/home/presentation/home_screen.dart';
import 'package:between_us/features/interactions/presentation/interaction_detail_screen.dart';
import 'package:between_us/features/notifications/presentation/notifications_screen.dart';
import 'package:between_us/features/pairing/presentation/pairing_screen.dart';
import 'package:between_us/features/pairing/presentation/welcome_envelope_screen.dart';
import 'package:between_us/features/profile/presentation/character_select_screen.dart';
import 'package:between_us/features/profile/presentation/display_name_screen.dart';
import 'package:between_us/features/profile/presentation/profile_screen.dart';
import 'package:between_us/features/profile/presentation/settings_screen.dart';
import 'package:between_us/features/sweet_jar/presentation/sweet_jar_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/screen_harness.dart';

class _Case {
  _Case(this.name, this.build, {HarnessData Function()? data})
      : data = data ?? HarnessData.new;

  final String name;
  final Widget Function() build;
  final HarnessData Function() data;
}

final _cases = <_Case>[
  _Case('Splash (waiting for profile)', () => const SplashScreen(),
      data: () => HarnessData(profileHangs: true)),
  _Case('Login', () => const LoginScreen(), data: () => HarnessData(signedIn: false)),
  _Case('Signup', () => const SignupScreen(), data: () => HarnessData(signedIn: false)),
  _Case('Display name', () => const DisplayNameScreen()),
  _Case('Character select', () => const CharacterSelectScreen()),
  _Case(
    'Pairing: create (no couple yet)',
    () => const PairingScreen(),
    data: () => HarnessData(couple: null),
  ),
  _Case('Pairing: create (invite code shown)', () => const PairingScreen(),
      data: () => HarnessData(
            couple: const Couple(
              id: 'c1',
              memberOne: 'u1',
              inviteCode: 'ABCD2345',
            ),
          )),
  _Case('Pairing: join', () => const PairingScreen(initialJoinTab: true),
      data: () => HarnessData(couple: null)),
  _Case('Welcome envelope (replay)', () => const WelcomeEnvelopeScreen(isReplay: true)),
  _Case('Home (standard)', () => const HomeScreen()),
  _Case('Home (offline banner)', () => const HomeScreen(),
      data: () => HarnessData(offline: true)),
  _Case('Home (Together + Sync Magic)', () => const HomeScreen(),
      data: () => HarnessData(togetherScene: true)),
  _Case('Home (empty notes & gestures)', () => const HomeScreen(),
      data: () => HarnessData(notes: const [], interactions: const [])),
  _Case(
    'Home (pending incoming request)',
    () => const HomeScreen(),
    data: () => HarnessData(
      interactions: [
        CoupleInteraction(
          id: 'req-resp-1',
          coupleId: 'c1',
          senderId: 'u2',
          receiverId: 'u1',
          interactionType: InteractionType.kiss,
          variant: KissVariant.cheek,
          createdAt: DateTime.now().toUtc(),
        ),
      ],
    ),
  ),
  _Case('Sweet Jar (notes)', () => const SweetJarScreen()),
  _Case('Sweet Jar (empty)', () => const SweetJarScreen(),
      data: () => HarnessData(jarNotes: const [])),
  _Case('Profile', () => const ProfileScreen()),
  _Case('Settings', () => const SettingsScreen()),
  _Case('Notifications', () => const NotificationsScreen()),
  _Case('Interaction detail', () => const InteractionDetailScreen(interactionId: 'i1')),
];

/// Widgets that must offer a >= 48dp touch target (WCAG 2.5.8 / Material).
final _touchTargetTypes = <Type>[
  IconButton,
  FilledButton,
  OutlinedButton,
  TextButton,
  ListTile,
  SwitchListTile,
  ActionChip,
  ChoiceChip,
];

/// Message + the "relevant error-causing widget" location from a Flutter error.
String _summarize(FlutterErrorDetails d) {
  final text = d.toString();
  final first = d.exceptionAsString().split('\n').first;
  final widget = RegExp(r'relevant error-causing widget was:\s*\n\s*([^\n]+)')
      .firstMatch(text)
      ?.group(1);
  return '$first${widget == null ? '' : '  @ $widget'}';
}

void main() {
  for (final c in _cases) {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      for (final brightness in [Brightness.dark, Brightness.light]) {
        testWidgets(
          '${c.name} @375px 1.6x ${locale.languageCode}/${brightness.name}: '
          'no overflow, correct direction, 48dp targets',
          (tester) async {
            // Capture framework errors with their full diagnostics so a
            // failure names the offending widget (file:line).
            final original = FlutterError.onError;
            final errors = <FlutterErrorDetails>[];
            FlutterError.onError = errors.add;
            try {
              await pumpScreen(
                tester,
                c.build(),
                locale: locale,
                brightness: brightness,
                textScale: 1.6,
                data: c.data(),
              );
              // Let the splash timeout (8s) fire so no timer outlives the test.
              if (c.name.startsWith('Splash')) {
                await tester.pump(const Duration(seconds: 9));
                await tester.pump(const Duration(milliseconds: 300));
              }
            } finally {
              FlutterError.onError = original;
            }

            // 1. No RenderFlex/overflow or other framework exception.
            expect(
              errors.map(_summarize).join('\n---\n'),
              isEmpty,
              reason: 'framework errors',
            );
            expect(tester.takeException(), isNull);

            // 2. Direction follows the locale.
            final ctx = tester.element(find.byType(Scaffold).first);
            expect(
              Directionality.of(ctx),
              locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            );

            // 3. Touch targets are at least 48dp tall (and wide for icons).
            final tooSmall = <String>[];
            for (final type in _touchTargetTypes) {
              for (final element in find.byType(type).evaluate()) {
                final box = element.renderObject as RenderBox?;
                if (box == null || !box.hasSize) continue;
                final minWidth = type == IconButton ? 48.0 : 0.0;
                if (box.size.height < 47.5 || box.size.width < minWidth - 0.5) {
                  tooSmall.add('$type ${box.size}');
                }
              }
            }
            expect(tooSmall, isEmpty, reason: tooSmall.join('; '));
          },
        );
      }
    }
  }
}
