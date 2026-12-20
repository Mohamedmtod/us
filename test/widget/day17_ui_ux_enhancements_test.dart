import 'package:between_us/core/constants/availability_ids.dart';
import 'package:between_us/core/constants/interaction_types.dart';
import 'package:between_us/core/localization/l10n/app_localizations.dart';
import 'package:between_us/core/localization/l10n/app_localizations_ar.dart';
import 'package:between_us/core/theme/starry_tokens.dart';
import 'package:between_us/core/theme/theme.dart';
import 'package:between_us/data/models/interaction_model.dart';
import 'package:between_us/data/models/user_model.dart';
import 'package:between_us/features/characters/presentation/outfit_color_sheet.dart';
import 'package:between_us/features/home/presentation/widgets/status_selectors.dart';
import 'package:between_us/features/interactions/presentation/interaction_detail_screen.dart';
import 'package:between_us/features/interactions/presentation/interactions_section.dart';
import 'package:between_us/features/messages/presentation/little_notes_section.dart';
import 'package:between_us/features/pairing/presentation/welcome_envelope_screen.dart';
import 'package:between_us/features/profile/presentation/profile_screen.dart';
import 'package:between_us/features/profile/presentation/settings_screen.dart';
import 'package:between_us/features/widget_sync/data/home_widget_service.dart';
import 'package:between_us/providers/auth_provider.dart';
import 'package:between_us/providers/character_scene_provider.dart';
import 'package:between_us/providers/couple_provider.dart';
import 'package:between_us/providers/interactions_provider.dart';
import 'package:between_us/providers/locale_provider.dart';
import 'package:between_us/providers/messages_provider.dart';
import 'package:between_us/providers/quick_notes_provider.dart';
import 'package:between_us/providers/theme_mode_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapTestApp(
  Widget child, {
  Locale locale = const Locale('ar'),
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    key: ValueKey('scope_${locale.languageCode}'),
    overrides: [
      localeProvider.overrideWith((ref) => locale),
      ...overrides,
    ],
    child: Consumer(
      builder: (context, ref, _) {
        final preset = ref.watch(themePresetProvider);
        final activeLocale = ref.watch(localeProvider);
        final activeTheme = AppTheme.forPreset(preset);
        return MaterialApp(
          locale: activeLocale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: activeTheme,
          darkTheme: activeTheme,
          themeMode: preset.isLight ? ThemeMode.light : ThemeMode.dark,
          home: child,
        );
      },
    ),
  );
}

void main() {
  testWidgets('SettingsScreen opens Language & Theme pickers (including Modern Twilight)',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    late ProviderContainer container;
    await tester.pumpWidget(
      _wrapTestApp(
        Consumer(
          builder: (context, ref, _) {
            container = ProviderScope.containerOf(context);
            return const SettingsScreen();
          },
        ),
        overrides: [
          currentProfileProvider.overrideWith(
            (ref) async => UserProfile(
              id: 'u1',
              displayName: 'Mohamed',
              avatarType: AvatarType.boy,
              createdAt: DateTime(2026),
            ),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Default theme is سحر الشفق (modernTwilight)
    expect(container.read(themePresetProvider), AppThemePreset.modernTwilight);
    expect(find.text('سحر الشفق'), findsOneWidget);

    // Tap Appearance -> opens grouped sheet with Night & Daylight presets
    await tester.tap(find.text('المظهر'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('كحلي ملكي'), findsOneWidget);
    await tester.tap(find.text('كحلي ملكي'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(themePresetProvider), AppThemePreset.royalNavy);
    expect(find.text('كحلي ملكي'), findsOneWidget);

    // Tap Language -> opens sheet with العربية / English
    await tester.tap(find.text('اللغة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('English'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(container.read(localeProvider).languageCode, 'en');
  });

  testWidgets('AvailabilityGridSelector renders 2x2 grid with can_call for Boy and Girl',
      (tester) async {
    AvailabilityId? picked;
    await tester.pumpWidget(
      _wrapTestApp(
        Scaffold(
          body: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;
              return AvailabilityGridSelector(
                title: l10n.statusAvailabilityTitle,
                selectedItem: AvailabilityId.available,
                labelBuilder: (item) => localizedAvailability(
                  l10n,
                  item,
                  avatarType: AvatarType.boy,
                ),
                onSelected: (v) => picked = v,
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('فاضي'), findsOneWidget);
    expect(find.text('تقدري ترني عليّ'), findsOneWidget);
    expect(find.text('هرد بعدين'), findsOneWidget);
    expect(find.text('مشغول شوية'), findsOneWidget);
    await tester.tap(find.text('تقدري ترني عليّ'));
    expect(picked, AvailabilityId.canCall);

    // Girl label
    await tester.pumpWidget(
      _wrapTestApp(
        Scaffold(
          body: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;
              return AvailabilityGridSelector(
                title: l10n.statusAvailabilityTitle_girl,
                selectedItem: AvailabilityId.canCall,
                labelBuilder: (item) => localizedAvailability(
                  l10n,
                  item,
                  avatarType: AvatarType.girl,
                ),
                onSelected: (_) {},
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('تقدر ترن عليّ'), findsOneWidget);
  });

  testWidgets('InteractionDetailScreen renders together_im_here and Send Back CTA',
      (tester) async {
    final imHereItem = CoupleInteraction(
      id: 'int-im-here-1',
      coupleId: 'c1',
      senderId: 'u2',
      receiverId: 'u1',
      interactionType: InteractionType.imHere,
      createdAt: DateTime.now().toUtc(),
    );

    await tester.pumpWidget(
      _wrapTestApp(
        const InteractionDetailScreen(interactionId: 'int-im-here-1'),
        overrides: [
          interactionsProvider.overrideWith((ref) => Stream.value([imHereItem])),
          currentProfileProvider.overrideWith(
            (ref) async => UserProfile(
              id: 'u1',
              displayName: 'Mohamed',
              avatarType: AvatarType.boy,
              createdAt: DateTime(2026),
            ),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('أنا هنا جنبك'), findsOneWidget);
    expect(find.text('أنا هنا جنبك 🤍'), findsOneWidget);
  });

  test('resolveWelcomeEnvelopeText replaces unlocalized Welcome seed in Arabic', () {
    expect(
      resolveWelcomeEnvelopeText('Welcome', 'رسالة افتراضية'),
      'رسالة افتراضية',
    );
    expect(
      resolveWelcomeEnvelopeText('  welcome ', 'رسالة افتراضية'),
      'رسالة افتراضية',
    );
    expect(
      resolveWelcomeEnvelopeText('وحشتيني يا تسبيح', 'رسالة افتراضية'),
      'وحشتيني يا تسبيح',
    );
  });

  testWidgets('ProfileScreen uses errorSurface on Delete Account and BirthDateCard has no overflow at 1.6x',
      (tester) async {
    await tester.pumpWidget(
      _wrapTestApp(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(375, 812),
            textScaler: TextScaler.linear(1.6),
          ),
          child: const ProfileScreen(),
        ),
        overrides: [
          currentProfileProvider.overrideWith(
            (ref) async => UserProfile(
              id: 'u1',
              displayName: 'Mohamed',
              avatarType: AvatarType.boy,
              createdAt: DateTime(2026),
            ),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    final deleteBtn = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'حذف الحساب'),
    );
    final bg = deleteBtn.style?.backgroundColor?.resolve({});
    expect(bg, StarryTokens.dark.errorSurface);
  });

  testWidgets('OutfitColorSheet renders live HEX swatch preview and semantic labels',
      (tester) async {
    await tester.pumpWidget(
      _wrapTestApp(
        Scaffold(
          body: OutfitColorSheet(
            profile: UserProfile(
              id: 'u1',
              displayName: 'Mohamed',
              avatarType: AvatarType.boy,
              outfitColorHex: '#1F6F5B',
              createdAt: DateTime(2026),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.bySemanticsLabel('Emerald'), findsOneWidget);
    expect(find.text('#1F6F5B'), findsWidgets);
  });

  test('Directional kiss resolution follows requesterAvatar ("who requests gets kissed")', () {
    expect(
      CharacterSceneResolver.gestureNameForMoment(
        type: InteractionType.kiss,
        variant: KissVariant.cheek,
        isReject: false,
        requesterAvatar: AvatarType.boy,
      ),
      'kiss_cheek_girl',
    );
    expect(
      CharacterSceneResolver.gestureNameForMoment(
        type: InteractionType.kiss,
        variant: KissVariant.head,
        isReject: false,
        requesterAvatar: AvatarType.boy,
      ),
      'kiss_head_girl',
    );
    expect(
      CharacterSceneResolver.gestureNameForMoment(
        type: InteractionType.kiss,
        variant: KissVariant.cheek,
        isReject: false,
        requesterAvatar: AvatarType.girl,
      ),
      'kiss_cheek',
    );
    expect(
      CharacterSceneResolver.gestureNameForMoment(
        type: InteractionType.kiss,
        variant: KissVariant.head,
        isReject: false,
        requesterAvatar: AvatarType.girl,
      ),
      'kiss_head',
    );

    final now = DateTime.now().toUtc();
    final boyProfile = UserProfile(
      id: 'u_boy',
      displayName: 'Mohamed',
      avatarType: AvatarType.boy,
      createdAt: now,
    );
    final girlProfile = UserProfile(
      id: 'u_girl',
      displayName: 'Tasbeeh',
      avatarType: AvatarType.girl,
      createdAt: now,
    );
    final boyRequestedKiss = CoupleInteraction(
      id: 'k1',
      coupleId: 'c1',
      senderId: 'u_boy',
      receiverId: 'u_girl',
      interactionType: InteractionType.kiss,
      variant: KissVariant.cheek,
      status: InteractionRequestStatus.accepted,
      createdAt: now,
      respondedAt: now,
    );
    final payloadForGirl = WidgetPayloadBuilder.build(
      myProfile: girlProfile,
      myStatus: null,
      partnerProfile: boyProfile,
      partnerStatus: null,
      manifestKeys: const {'together_kiss_cheek_girl'},
      activeMoment: boyRequestedKiss,
      now: now,
    );
    expect(payloadForGirl['active_moment_requester'], 'boy');
  });

  test('localizedInteractionActionCta returns action-specific verbs for boy and girl', () {
    final l10n = AppLocalizationsAr();

    expect(
      localizedInteractionActionCta(l10n, InteractionType.hug, viewerIsGirl: false),
      'احضنها 🤍',
    );
    expect(
      localizedInteractionActionCta(l10n, InteractionType.hug, viewerIsGirl: true),
      'احضنيه 🤍',
    );
    expect(
      localizedInteractionActionCta(
        l10n,
        InteractionType.kiss,
        variant: KissVariant.cheek,
        viewerIsGirl: false,
      ),
      'بوسها 🤍',
    );
    expect(
      localizedInteractionActionCta(
        l10n,
        InteractionType.kiss,
        variant: KissVariant.cheek,
        viewerIsGirl: true,
      ),
      'بوسيه 🤍',
    );
    expect(
      localizedInteractionActionCta(
        l10n,
        InteractionType.kiss,
        variant: KissVariant.head,
        viewerIsGirl: false,
      ),
      'بوس راسها 🤍',
    );
    expect(
      localizedInteractionActionCta(
        l10n,
        InteractionType.kiss,
        variant: KissVariant.head,
        viewerIsGirl: true,
      ),
      'بوسي راسه 🤍',
    );
    expect(
      localizedInteractionActionCta(l10n, InteractionType.cheerUp, viewerIsGirl: false),
      'فرفشها 🤍',
    );
    expect(
      localizedInteractionActionCta(l10n, InteractionType.cheerUp, viewerIsGirl: true),
      'فرفشيه 🤍',
    );
    expect(
      localizedInteractionActionCta(l10n, InteractionType.imHere, viewerIsGirl: true),
      'أنا هنا جنبك 🤍',
    );
    expect(
      localizedInteractionActionCta(l10n, InteractionType.thinkingOfYou, viewerIsGirl: false),
      'بفكر فيكي 🤍',
    );
    expect(
      localizedInteractionActionCta(l10n, InteractionType.thinkingOfYou, viewerIsGirl: true),
      'بفكر فيك 🤍',
    );
    expect(
      localizedInteractionActionCta(l10n, InteractionType.goodNight, viewerIsGirl: false),
      'تصبحي على خير 🤍',
    );
    expect(
      localizedInteractionActionCta(l10n, InteractionType.goodNight, viewerIsGirl: true),
      'تصبح على خير 🤍',
    );
  });

  test('QuickNotesNotifier supports add, replace, remove, unlimited count, and reset', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = QuickNotesNotifier();
    const defaults = ['وحشتيني 🤍', 'اشرب مية'];

    await notifier.replaceNoteAt(1, 'كلي كويس 🤍', fallbackDefaults: defaults);
    expect(notifier.state, ['وحشتيني 🤍', 'كلي كويس 🤍']);

    for (var i = 0; i < 12; i++) {
      await notifier.addNote('رسالة $i', fallbackDefaults: defaults);
    }
    expect(notifier.state!.length, 14);

    await notifier.removeNoteAt(0, fallbackDefaults: defaults);
    expect(notifier.state!.length, 13);
    expect(notifier.state!.contains('وحشتيني 🤍'), isFalse);

    await notifier.resetToDefaults();
    expect(notifier.state, isNull);
  });

  testWidgets('LittleNotesSection + chip opens manager sheet and adds custom quick note',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      _wrapTestApp(
        Scaffold(
          body: ListView(
            children: [
              LittleNotesSection(now: DateTime.now().toUtc()),
            ],
          ),
        ),
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          currentCoupleProvider.overrideWith((ref) async => null),
          currentProfileProvider.overrideWith(
            (ref) async => UserProfile(
              id: 'u1',
              displayName: 'Mohamed',
              avatarType: AvatarType.boy,
              createdAt: DateTime(2026),
            ),
          ),
          partnerProfileProvider.overrideWith((ref) async => null),
          messagesProvider.overrideWith((ref) => Stream.value(const [])),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final addChip = find.byKey(const ValueKey('quick_notes_add_chip'));
    expect(addChip, findsOneWidget);
    await tester.tap(addChip);
    await tester.pumpAndSettle();

    expect(find.text('الرسايل السريعة'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'خلي بالك من نفسك');
    await tester.tap(find.text('إضافة'));
    await tester.pumpAndSettle();

    expect(find.text('خلي بالك من نفسك'), findsWidgets);
  });

  testWidgets('Theme preset switches from Light to Velvet Rose immediately without restart',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      ThemeModeNotifier.prefsKey: 'light',
    });
    final migrated = await ThemePresetNotifier.load();
    expect(migrated, AppThemePreset.light);

    late ProviderContainer container;
    await tester.pumpWidget(
      _wrapTestApp(
        Consumer(
          builder: (context, ref, _) {
            container = ProviderScope.containerOf(context);
            return Text(
              ref.watch(themePresetProvider).id,
              style: TextStyle(color: context.starry.textPrimary),
            );
          },
        ),
        overrides: [
          themePresetProvider.overrideWith(
            (ref) => ThemePresetNotifier(migrated),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('light'), findsOneWidget);

    await container
        .read(themePresetProvider.notifier)
        .setPreset(AppThemePreset.velvetRose);
    await tester.pumpAndSettle();

    expect(find.text('velvet_rose'), findsOneWidget);
    final ctx = tester.element(find.text('velvet_rose'));
    expect(Theme.of(ctx).brightness, Brightness.dark);
    expect(ctx.starry.backdropTop, StarryTokens.velvetRose.backdropTop);
  });

  testWidgets('Settings 6-preset theme picker fits 375px at 1.6x text scale in AR and EN',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    for (final locale in [const Locale('ar'), const Locale('en')]) {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(375, 812),
            textScaler: TextScaler.linear(1.6),
          ),
          child: _wrapTestApp(
            const SettingsScreen(),
            locale: locale,
            overrides: [
              currentProfileProvider.overrideWith(
                (ref) async => const UserProfile(
                  id: 'u1',
                  displayName: 'Mohamed',
                  avatarType: AvatarType.boy,
                ),
              ),
              currentCoupleProvider.overrideWith((ref) async => null),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.text(locale.languageCode == 'ar' ? 'المظهر' : 'Appearance'),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(locale.languageCode == 'ar' ? 'كحلي ملكي' : 'Royal Navy'),
        findsOneWidget,
      );
      expect(
        find.text(locale.languageCode == 'ar' ? 'بحر الليل' : 'Ocean Night'),
        findsOneWidget,
      );
      expect(
        find.text(locale.languageCode == 'ar' ? 'ورد المخمل' : 'Velvet Rose'),
        findsOneWidget,
      );
      expect(
        find.text(locale.languageCode == 'ar' ? 'قهوة بالليل' : 'Midnight Mocha'),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.text(locale.languageCode == 'ar' ? 'دفا الغروب' : 'Peach Glow'),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(locale.languageCode == 'ar' ? 'نسيم السما' : 'Azure Breeze'),
        findsOneWidget,
      );
      expect(
        find.text(locale.languageCode == 'ar' ? 'حرير وكريم' : 'Warm Silk'),
        findsOneWidget,
      );
      expect(
        find.text(locale.languageCode == 'ar' ? 'نعناع الصبح' : 'Morning Mint'),
        findsOneWidget,
      );
      expect(
        find.text(locale.languageCode == 'ar' ? 'دفا الغروب' : 'Peach Glow'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
