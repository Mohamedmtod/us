import 'package:between_us/core/theme/app_icons.dart';
import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/constants/sweet_jar_categories.dart';
import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/data/models/sweet_jar_note_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/features/authentication/presentation/login_screen.dart';
import 'package:between_us/features/authentication/presentation/signup_screen.dart';
import 'package:between_us/features/home/presentation/home_screen.dart';
import 'package:between_us/features/interactions/presentation/interaction_detail_screen.dart';
import 'package:between_us/features/sweet_jar/presentation/sweet_jar_screen.dart';
import 'package:between_us/shared/widgets/starry_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/screen_harness.dart';

void main() {
  group('Day 20 — Pre-launch StarryAppBar & polish', () {
    testWidgets(
      'HomeScreen renders StarryAppBar with brand lockup & glass action cluster without overflow (dark & light)',
      (tester) async {
        for (final brightness in [Brightness.dark, Brightness.light]) {
          await pumpScreen(
            tester,
            const HomeScreen(),
            locale: const Locale('ar'),
            brightness: brightness,
            size: const Size(375, 812),
          );

          expect(find.byType(StarryAppBar), findsOneWidget);
          expect(find.byType(StarryHomeBrandTitle), findsOneWidget);
          expect(find.byType(StarryGlassActionCluster), findsOneWidget);
          expect(find.text('بينّا'), findsOneWidget);
          expect(find.byIcon(AppIcons.sweetJar), findsOneWidget);
          expect(find.byIcon(AppIcons.settings), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'SweetJarScreen category ChoiceChips hide default checkmark to prevent icon overlap',
      (tester) async {
        await pumpScreen(
          tester,
          const SweetJarScreen(),
          locale: const Locale('ar'),
          brightness: Brightness.dark,
        );

        final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
        final withAvatar = chips.where((c) => c.avatar != null).toList();
        expect(withAvatar.length, greaterThanOrEqualTo(5));
        for (final chip in withAvatar) {
          expect(chip.showCheckmark, isFalse);
        }
      },
    );

    testWidgets(
      'Incoming interaction banner and detail screen use sender gender (Girl -> Boy goodNight)',
      (tester) async {
        final incoming = CoupleInteraction(
          id: 'ix-goodnight-1',
          coupleId: 'c1',
          senderId: 'u2',
          receiverId: 'u1',
          interactionType: InteractionType.goodNight,
          createdAt: DateTime.now().toUtc(),
        );
        final data = HarnessData(
          me: const UserProfile(
            id: 'u1',
            displayName: 'Mohamed',
            avatarType: AvatarType.boy,
          ),
          partner: const UserProfile(
            id: 'u2',
            displayName: 'Tasbeeh',
            avatarType: AvatarType.girl,
          ),
          interactions: [incoming],
        );

        await pumpScreen(
          tester,
          const HomeScreen(),
          locale: const Locale('ar'),
          brightness: Brightness.dark,
          size: const Size(375, 1600),
          data: data,
        );

        expect(find.textContaining('بعتتلك تصبح على خير'), findsOneWidget);
        expect(find.textContaining('بعتتلك تصبحي على خير'), findsNothing);

        await pumpScreen(
          tester,
          const InteractionDetailScreen(interactionId: 'ix-goodnight-1'),
          locale: const Locale('ar'),
          brightness: Brightness.dark,
          data: data,
        );

        expect(find.text('تصبح على خير'), findsOneWidget);
      },
    );

    testWidgets(
      'SignupScreen includes language toggle matching LoginScreen',
      (tester) async {
        await pumpScreen(
          tester,
          const SignupScreen(),
          locale: const Locale('ar'),
          brightness: Brightness.dark,
          data: HarnessData(signedIn: false),
        );

        expect(find.text('English'), findsOneWidget);
        expect(find.byIcon(AppIcons.language), findsOneWidget);
      },
    );

    testWidgets(
      'LoginScreen shows forgot password link and opens reset dialog',
      (tester) async {
        await pumpScreen(
          tester,
          const LoginScreen(),
          locale: const Locale('ar'),
          brightness: Brightness.dark,
          data: HarnessData(signedIn: false),
        );

        final forgot = find.text('نسيت كلمة المرور؟');
        expect(forgot, findsOneWidget);
        await tester.tap(forgot);
        await tester.pumpAndSettle();

        expect(find.text('استعادة كلمة المرور'), findsOneWidget);
        expect(find.text('إرسال الرابط'), findsOneWidget);
        expect(find.text('إلغاء'), findsOneWidget);
      },
    );

    testWidgets(
      'SweetJarScreen delete dialog uses compact side-by-side actions with explicit text',
      (tester) async {
        final now = DateTime.now().toUtc();
        final data = HarnessData(
          me: const UserProfile(
            id: 'u1',
            displayName: 'Mohamed',
            avatarType: AvatarType.boy,
          ),
          jarNotes: [
            SweetJarNote(
              id: 'n1',
              coupleId: 'c1',
              authorId: 'u1',
              category: SweetJarCategory.general,
              content: 'كلمة حلوة',
              createdAt: now,
              updatedAt: now,
            ),
          ],
        );

        await pumpScreen(
          tester,
          const SweetJarScreen(),
          locale: const Locale('ar'),
          brightness: Brightness.dark,
          data: data,
        );

        expect(find.byType(FloatingActionButton), findsOneWidget);
        await tester.tap(find.byIcon(AppIcons.delete).first);
        await tester.pumpAndSettle();

        expect(find.text('إلغاء'), findsOneWidget);
        expect(find.text('حذف'), findsOneWidget);
        final deleteBtn = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'حذف'),
        );
        final minSize = deleteBtn.style?.minimumSize?.resolve({});
        expect(minSize?.width, isNot(double.infinity));
      },
    );
  });
}
