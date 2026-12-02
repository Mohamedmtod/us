import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/data/repositories/auth_repository.dart';
import 'package:between_us/data/repositories/profile_repository.dart';
import 'package:between_us/features/profile/presentation/character_select_screen.dart';
import 'package:between_us/features/profile/presentation/onboarding_state.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _SignedInAuthRepo implements AuthRepository {
  @override
  User? get currentUser => const User(
        id: 'u-girl',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: '2026-12-01T00:00:00Z',
      );

  @override
  Stream<AuthState> get onAuthStateChange => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CapturingProfileRepo implements ProfileRepository {
  UserProfile? saved;

  @override
  Future<UserProfile?> fetchProfile(String userId) async => saved;

  @override
  Future<UserProfile> upsertProfile(UserProfile profile) async {
    saved = profile;
    return profile;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<_CapturingProfileRepo> _pumpAndContinue(
  WidgetTester tester, {
  required Locale locale,
  required String tapLabel,
}) async {
  final repo = _CapturingProfileRepo();
  final router = GoRouter(
    initialLocation: '/onboarding/character_select',
    routes: [
      GoRoute(
        path: '/onboarding/character_select',
        builder: (_, _) => const CharacterSelectScreen(),
      ),
      GoRoute(
        path: '/onboarding/display_name',
        builder: (_, _) => const Scaffold(body: Text('NAME')),
      ),
      GoRoute(
        path: '/pairing/create',
        builder: (_, _) => const Scaffold(body: Text('PAIRING')),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(_SignedInAuthRepo()),
        profileRepositoryProvider.overrideWithValue(repo),
        onboardingDraftProvider.overrideWith(
          (ref) => const OnboardingDraft(displayName: 'Tasbeeh D9'),
        ),
      ],
      child: MaterialApp.router(
        theme: AppTheme.dark(),
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));

  await tester.tap(find.text(tapLabel));
  await tester.pump(const Duration(milliseconds: 300));

  final l10n = await AppLocalizations.delegate.load(locale);
  await tester.tap(find.text(l10n.onboardingContinue));
  await tester.pump(const Duration(milliseconds: 500));
  return repo;
}

void main() {
  testWidgets('tapping the girl card then Continue saves avatar_type = girl (ar)',
      (tester) async {
    final repo = await _pumpAndContinue(
      tester,
      locale: const Locale('ar'),
      tapLabel: 'تسبيح (بنت)',
    );
    expect(repo.saved?.avatarType, AvatarType.girl);
    expect(repo.saved?.displayName, 'Tasbeeh D9');
    expect(find.text('PAIRING'), findsOneWidget);
  });

  testWidgets('tapping the girl card then Continue saves avatar_type = girl (en)',
      (tester) async {
    final repo = await _pumpAndContinue(
      tester,
      locale: const Locale('en'),
      tapLabel: 'Tasbeeh (Girl)',
    );
    expect(repo.saved?.avatarType, AvatarType.girl);
  });

  testWidgets('leaving the default saves boy', (tester) async {
    final repo = await _pumpAndContinue(
      tester,
      locale: const Locale('en'),
      tapLabel: 'Mohamed (Boy)',
    );
    expect(repo.saved?.avatarType, AvatarType.boy);
  });
}
