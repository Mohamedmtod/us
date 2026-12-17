# Day 16 Report — Comprehensive UI/UX & Widget Polish (`ADR-ENV-21`)

**Date:** 2026-12-16
**Scope:** Resolved all 13 P0/P1/P2 findings from the 34-screenshot full-app & widget audit (`UIUX/`), verified all automated checks (including WCAG contrast), rebuilt Release APK, and re-verified live on `RMX2170` (`326b22a7`) and `emulator-5554`.

---

## Implemented Fixes

1. **Contracts & Egyptian Copy (`ADR-ENV-21` — `DECISIONS.md`, `CONTRACTS.md §8`, `app_messages_{ar,en}.arb`):**
   - Added 6 `_girl` twins (`interaction_cheer_up_girl`, `interaction_thinking_of_you_girl`, `interaction_good_night_girl`, `interactionsIncomingTitle_girl`, `sweetJarCategoryMissMe_girl`, `kissVariantSheetTitle_girl`) so Boy sees `فرفشي` / `بفكر فيكي` / `تصبحي على خير` / `بعتتلك` / `لما توحشيني 🤍` and Girl sees masculine equivalents.
   - Added `kissVariantSheetTitle`, `outfitSliderHue`, `outfitSliderLightness`, `outfitResetShort`.
   - Polished `statusAvailabilityTitle` (`أقدر أرد؟`), `notificationsChannelAndroid` (`الإشعارات شغّالة على موبايلك 🤍`), and `settingsTogetherMode` (`وضع مع بعض`).
2. **Mask Precision (`tool/build_outfit_masks.dart`):**
   - Expanded `together_studying` `girl_top` band to capture Tasbeeh's sleeves above the desk (`11089px` vs `4029px`).
   - Expanded `together_hug` `girl_hijab` band + `maxStartY` (`0.76`) to capture the trailing hijab tail behind her elbow (`9466px`).
   - Verified Gate 0 max skin/hair overlap **`0.35% <= 0.50%`** and synced all `29/29` scenes.
3. **Theme, Light Mode & Opaque Bottom Sheets (`lib/core/theme/`):**
   - Added opaque `sheetSurface` + `showDragHandle: true` in `bottomSheetTheme`.
   - Added `chipTheme` (`controlBorder`), unified `floatingActionButtonTheme`, and set Light `accent: deepTwilightPurple` / `onAccent: lightCard` (`> 10:1` WCAG contrast).
   - Added `OutfitPalette.checkmarkColorFor` and `hueGradientColors`.
4. **Home, Modals & Secondary Screens:**
   - Added `FadingHorizontalScroll` (`ShaderMask` trailing fade) and `ambienceGreetingIcon` (time-of-day sun/sunset/moon icon).
   - Removed duplicate heart circle in `home_screen.dart` normal-mode sync pill.
   - Upgraded `outfit_color_sheet.dart` (luminance-aware checkmarks, labeled Hue/Lightness gradient sliders, hidden `0/7`, balanced single-line buttons), Kiss Variant sheet (title + emoji cards), `interaction_request_banner.dart` (`OutlinedButton`), and `interaction_moment.dart` (`OutlinedButton.icon` pill Skip).
   - Polished `sweet_jar_screen.dart` (removed duplicate AppBar `+` and duplicate sparkle), `settings_screen.dart` & `profile_screen.dart` (error-colored `فك الربط` / `حذف الحساب`), `birth_date_card.dart` (compact layout), and `welcome_envelope_screen.dart` (no duplicate replay header, styled opened letter card).
5. **Android Widget & Splash (`android/`):**
   - Inset & sharpened `ic_launcher_foreground.xml` crescent tip.
   - Added `android:layoutDirection="rtl"` on `widget_request_actions` (`قبول 🤍` always on right).
   - Moved pending request pills to native vector-crisp `widget_moment_badge` with semantic teal (`widget_badge_teal_bg.xml`) and slate (`widget_badge_slate_bg.xml`) backgrounds.
   - Added live `Together Mode` (`together_{activity}`) rendering in `BetweenUsWidgetHelper.kt`.

---

## Verification Evidence
- `flutter analyze --no-pub` → **No issues found!**
- `dart run tool/sync_character_assets.dart --dry-run` → **✓ 29 scenes validated**
- `flutter test --no-pub test/unit test/widget_test.dart test/widget` → **270/270 All tests passed!** (including all 20 `day10_design_system_test.dart` WCAG & guard tests)
- Release APK `build/app/outputs/flutter-apk/app-release.apk` (`70.6MB`, `debug-signed release`) `resources.arsc` → **`manifest=29 found_in_arsc=29`**, `missing: []`, all 5 widget BG drawables bundled.
- Live visual re-capture in `UIUX/` (`34/34` valid `1080×2400` PNGs) + `RMX2170` `logcat` clean (**zero** `TransactionTooLargeException` or `FATAL EXCEPTION`).

## Remaining / Unverified
- `iOS` build & WidgetKit (`unverified`, no Mac).
- Owner actions before launch: purge `qa.*@gmail.com` / test Sweet Jar / Welcome Envelope test strings (`SSSSS`, `SS`, `"Welcome"`) in Supabase, re-enable **Confirm email**, and optionally configure `android/key.properties` for Play Store signing.
