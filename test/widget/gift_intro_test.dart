import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/features/intro/presentation/gift_intro_screen.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:between_us/providers/theme_mode_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _buildRouterApp({required Locale locale}) {
  final router = GoRouter(
    initialLocation: '/intro',
    routes: [
      GoRoute(
        path: '/intro',
        builder: (_, _) => const GiftIntroScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (_, _) => const Scaffold(body: Text('LOGIN_REACHED')),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      currentProfileProvider.overrideWith((ref) async => null),
    ],
    child: MaterialApp.router(
      theme: AppTheme.forPreset(AppThemePreset.modernTwilight),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: const TextScaler.linear(1.6),
          disableAnimations: true,
        ),
        child: child!,
      ),
      routerConfig: router,
    ),
  );
}

void main() {
  testWidgets(
    'GiftIntroScreen flows through 3 pages and persists seen flag (AR RTL 375px / 1.6x)',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildRouterApp(locale: const Locale('ar')));
      await tester.pumpAndSettle();

      expect(find.text('من محمد لـ تسبيح 🤍'), findsOneWidget);
      expect(find.text('عملتلك مكان صغير لينا إحنا وبس'), findsOneWidget);

      await tester.tap(find.text('كمّلي 🤍'));
      await tester.pumpAndSettle();
      expect(find.text('حاجات صغيرة.. بس تفرق'), findsOneWidget);

      await tester.tap(find.text('وفيه كمان..'));
      await tester.pumpAndSettle();
      expect(find.text('هديتك جاهزة يا تسبيح'), findsOneWidget);

      await tester.tap(find.text('افتحي هديتك 🤍'));
      await tester.pumpAndSettle();

      expect(find.text('LOGIN_REACHED'), findsOneWidget);
      expect(await GiftIntroPrefs.hasSeen(), isTrue);
    },
  );

  testWidgets(
    'GiftIntroScreen renders cleanly in EN LTR 375px / 1.6x and skip marks seen',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(_buildRouterApp(locale: const Locale('en')));
      await tester.pumpAndSettle();

      expect(find.text('From Mohamed to Tasbeeh 🤍'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('LOGIN_REACHED'), findsOneWidget);
      expect(await GiftIntroPrefs.hasSeen(), isTrue);
    },
  );
}
