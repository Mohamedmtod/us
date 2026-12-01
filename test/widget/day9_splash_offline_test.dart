import 'dart:async';

import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/features/authentication/presentation/splash_screen.dart';
import 'package:between_us/data/repositories/auth_repository.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

User _fakeUser() => const User(
      id: 'u1',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: '2026-12-01T00:00:00Z',
    );

class _SignedInAuthRepo implements AuthRepository {
  @override
  User? get currentUser => _fakeUser();

  @override
  Stream<AuthState> get onAuthStateChange => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _app(List<Override> overrides) {
  final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: '/home',
        builder: (_, _) => const Scaffold(body: Text('HOME_REACHED')),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (_, _) => const Scaffold(body: Text('LOGIN_REACHED')),
      ),
    ],
  );
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp.router(
      theme: AppTheme.dark(),
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    ),
  );
}

void main() {
  testWidgets(
    'signed-in user with a hanging profile request leaves splash for /home '
    'after the timeout instead of spinning forever',
    (tester) async {
      await tester.pumpWidget(
        _app([
          authRepositoryProvider.overrideWithValue(_SignedInAuthRepo()),
          currentProfileProvider.overrideWith(
            (ref) => Completer<Null>().future, // never completes
          ),
        ]),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('HOME_REACHED'), findsNothing);

      await tester.pump(const Duration(seconds: 9));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('HOME_REACHED'), findsOneWidget);
      expect(find.text('LOGIN_REACHED'), findsNothing);
    },
  );

  testWidgets('signed-in user whose profile request throws offline opens /home',
      (tester) async {
    await tester.pumpWidget(
      _app([
        authRepositoryProvider.overrideWithValue(_SignedInAuthRepo()),
        currentProfileProvider.overrideWith(
          (ref) async => throw Exception('SocketException: offline'),
        ),
      ]),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('HOME_REACHED'), findsOneWidget);
    expect(find.text('LOGIN_REACHED'), findsNothing);
  });
}
