import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/data/repositories/auth_repository.dart';
import 'package:between_us/features/authentication/presentation/reset_password_screen.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:between_us/providers/theme_mode_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthRepo implements AuthRepository {
  String? updatedPassword;

  @override
  User? get currentUser => null;

  @override
  Stream<AuthState> get onAuthStateChange => const Stream.empty();

  @override
  Future<void> updatePassword(String newPassword) async {
    updatedPassword = newPassword;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _buildApp(_FakeAuthRepo repo) {
  final router = GoRouter(
    initialLocation: '/auth/reset_password',
    routes: [
      GoRoute(
        path: '/auth/reset_password',
        builder: (_, _) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/splash',
        builder: (_, _) => const Scaffold(body: Text('SPLASH_REACHED')),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(repo),
    ],
    child: MaterialApp.router(
      theme: AppTheme.forPreset(AppThemePreset.modernTwilight),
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
  testWidgets('ResetPasswordScreen validates mismatch and updates matching password',
      (tester) async {
    final repo = _FakeAuthRepo();
    await tester.pumpWidget(_buildApp(repo));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(2));

    await tester.enterText(fields.at(0), 'NewSecret123');
    await tester.enterText(fields.at(1), 'Different456');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('كلمتا المرور غير متطابقتين'), findsOneWidget);
    expect(repo.updatedPassword, isNull);

    await tester.enterText(fields.at(1), 'NewSecret123');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(repo.updatedPassword, 'NewSecret123');
    expect(find.text('SPLASH_REACHED'), findsOneWidget);
  });
}
