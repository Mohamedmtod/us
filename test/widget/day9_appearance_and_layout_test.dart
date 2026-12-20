import 'package:between_us/app.dart';
import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/data/models/couple_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/features/authentication/presentation/login_screen.dart';
import 'package:between_us/features/profile/presentation/character_select_screen.dart';
import 'package:between_us/features/profile/presentation/settings_screen.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:between_us/providers/couple_provider.dart';
import 'package:between_us/providers/theme_mode_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(
  Widget home, {
  required Locale locale,
  required ThemeMode mode,
  double textScale = 1.0,
}) {
  return ProviderScope(
    overrides: [
      currentCoupleProvider.overrideWith(
        (ref) async => const Couple(id: 'c1', memberOne: 'u1', memberTwo: 'u2'),
      ),
      currentProfileProvider.overrideWith(
        (ref) async => const UserProfile(
          id: 'u1',
          displayName: 'Mohamed',
          avatarType: AvatarType.boy,
        ),
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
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
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: home,
    ),
  );
}

void main() {
  test('themeModeProvider defaults to dark', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(themeModeProvider), ThemeMode.dark);
    expect(const BetweenUsApp(), isA<Widget>());
  });

  for (final locale in const [Locale('ar'), Locale('en')]) {
    for (final mode in const [ThemeMode.dark, ThemeMode.light]) {
      testWidgets(
        'Settings/Login/CharacterSelect fit 375px at 1.6x text '
        '(${locale.languageCode}, ${mode.name}) without overflow',
        (tester) async {
          tester.view.physicalSize = const Size(375, 812);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);

          for (final screen in const <Widget>[
            SettingsScreen(),
            LoginScreen(),
            CharacterSelectScreen(),
          ]) {
            await tester.pumpWidget(
              _app(screen, locale: locale, mode: mode, textScale: 1.6),
            );
            await tester.pump(const Duration(milliseconds: 400));
            expect(
              tester.takeException(),
              isNull,
              reason: '${screen.runtimeType} ${locale.languageCode} ${mode.name}',
            );
          }

          final dir = Directionality.of(
            tester.element(find.byType(Scaffold).first),
          );
          expect(
            dir,
            locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
        },
      );
    }
  }

  testWidgets('Settings appearance row toggles Dark <-> Light and persists',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    late ProviderContainer container;
    await tester.pumpWidget(
      _app(
        Consumer(
          builder: (context, ref, _) {
            container = ProviderScope.containerOf(context);
            return const SettingsScreen();
          },
        ),
        locale: const Locale('en'),
        mode: ThemeMode.dark,
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(await ThemePresetNotifier.load(), AppThemePreset.modernTwilight);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Twilight Glow'), findsOneWidget);
    await tester.tap(find.text('Appearance'));
    await tester.pumpAndSettle();
    expect(find.text('Starry Us'), findsOneWidget);
    expect(find.text('Royal Navy'), findsOneWidget);
    await tester.ensureVisible(find.text('Lavender Cloud'));
    await tester.pumpAndSettle();
    expect(find.text('Lavender Cloud'), findsOneWidget);
    await tester.tap(find.text('Lavender Cloud'));
    await tester.pumpAndSettle();
    expect(container.read(themePresetProvider), AppThemePreset.light);
    expect(find.text('Lavender Cloud'), findsOneWidget);
    await tester.runAsync(() async {
      expect(await ThemePresetNotifier.load(), AppThemePreset.light);
    });
  });
}
