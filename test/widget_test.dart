import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/features/authentication/presentation/login_screen.dart';
import 'package:between_us/features/characters/presentation/character_renderer.dart';
import 'package:between_us/features/profile/presentation/character_select_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapWithApp(Widget child, {Locale locale = const Locale('ar')}) {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    ),
  );
}

void main() {
  testWidgets('CharacterRenderer renders boy and girl placeholders', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithApp(
        const Scaffold(
          body: Row(
            children: [
              CharacterRenderer(avatarType: AvatarType.boy),
              CharacterRenderer(avatarType: AvatarType.girl),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsNWidgets(2));
  });

  testWidgets('LoginScreen renders in Arabic RTL and English LTR', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithApp(const LoginScreen(), locale: const Locale('ar')),
    );
    await tester.pumpAndSettle();
    expect(find.text('أهلاً بيك تاني'), findsOneWidget);

    await tester.pumpWidget(
      _wrapWithApp(const LoginScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('CharacterSelectScreen allows switching boy and girl', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithApp(const CharacterSelectScreen(), locale: const Locale('en')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mohamed (Boy)'), findsOneWidget);
    expect(find.text('Tasbeeh (Girl)'), findsOneWidget);

    await tester.tap(find.text('Tasbeeh (Girl)'));
    await tester.pumpAndSettle();

    final girlRadio = tester.widget<Radio<AvatarType>>(
      find.byWidgetPredicate(
        (w) => w is Radio<AvatarType> && w.value == AvatarType.girl,
      ),
    );
    expect(girlRadio.value, AvatarType.girl);
  });
}
