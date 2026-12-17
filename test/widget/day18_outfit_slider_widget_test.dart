import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/features/characters/presentation/outfit_color_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapSheet({
  required UserProfile profile,
  Locale locale = const Locale('ar'),
  double textScale = 1.0,
}) {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.dark(),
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
          size: const Size(375, 812),
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: Scaffold(
        body: SizedBox(
          width: 375,
          child: OutfitColorSheet(profile: profile),
        ),
      ),
    ),
  );
}

void main() {
  final boyProfile = UserProfile(
    id: 'u1',
    displayName: 'Mohamed',
    avatarType: AvatarType.boy,
    createdAt: DateTime(2026),
  );

  group('Day 18 — OutfitColorSheet Integrated Sliders & RTL/LTR', () {
    testWidgets('renders 3 integrated gradient sliders with zero overflow at 375px 1.6x in AR and EN',
        (tester) async {
      for (final locale in [const Locale('ar'), const Locale('en')]) {
        await tester.pumpWidget(
          _wrapSheet(profile: boyProfile, locale: locale, textScale: 1.6),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('outfit_hue_slider')), findsOneWidget);
        expect(find.byKey(const ValueKey('outfit_saturation_slider')), findsOneWidget);
        expect(find.byKey(const ValueKey('outfit_lightness_slider')), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('dragging Hue on gray boyPants lifts saturation and changes HEX; Saturation=0 produces gray',
        (tester) async {
      await tester.pumpWidget(_wrapSheet(profile: boyProfile));
      await tester.pumpAndSettle();

      // Switch to boyPants (#A6A9B6 default gray)
      await tester.tap(find.text('البنطلون'));
      await tester.pumpAndSettle();

      final hueSlider = find.descendant(
        of: find.byKey(const ValueKey('outfit_hue_slider')),
        matching: find.byType(Slider),
      );
      await tester.drag(hueSlider, const Offset(80, 0));
      await tester.pumpAndSettle();

      final hexField = tester.widget<TextField>(find.byType(TextField));
      final liftedHex = hexField.controller!.text;
      expect(liftedHex, isNotEmpty);
      expect(liftedHex, isNot('#A6A9B6'));

      // Drag Saturation slider to 0 -> neutral gray (R, G, B within +/- 2)
      final satSlider = find.descendant(
        of: find.byKey(const ValueKey('outfit_saturation_slider')),
        matching: find.byType(Slider),
      );
      await tester.drag(satSlider, const Offset(400, 0));
      await tester.pumpAndSettle();

      final grayHex = hexField.controller!.text;
      final r = int.parse(grayHex.substring(1, 3), radix: 16);
      final g = int.parse(grayHex.substring(3, 5), radix: 16);
      final b = int.parse(grayHex.substring(5, 7), radix: 16);
      expect((r - g).abs(), lessThanOrEqualTo(2));
      expect((g - b).abs(), lessThanOrEqualTo(2));

      // Reset clears back to default
      await tester.ensureVisible(find.text('الافتراضي'));
      await tester.tap(find.text('الافتراضي'));
      await tester.pumpAndSettle();
      expect(hexField.controller!.text, isEmpty);
    });
  });
}
