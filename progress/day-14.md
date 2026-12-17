# Day 14 Report — Personalization, Waist-Up V2 Art, Zero-Bleed Multi-Piece Outfit Colors & Live QA

**Date:** 2026-12-11 / 2026-12-12  
**ADR:** `ADR-ENV-19`  
**Status:** Complete & Verified live across both connected devices (`RMX2170` `326b22a7` + `emulator-5554`)

---

## Summary of Work Done

1. **Schema & Backend (`ADR-ENV-19`)**
   - Pushed remote migration `supabase/migrations/20261211000100_adr_env_19_personalization.sql` (`npx supabase db push --remote`): added `'coding'` and `'homework'` to `user_statuses.activity_id` and added 3 hex columns (`outfit_color_hex`, `outfit_secondary_hex`, `outfit_tertiary_hex`) with `^#[0-9A-Fa-f]{6}$` constraint on `public.profiles`.
   - Deployed `push-dispatch` Edge Function (`v5`, `ACTIVE`, `verify_jwt: false`) with warm first-person Mohamed ↔ Tasbeeh Egyptian copy, lock-screen-safe note alerts (`سيبتلك كلمة حلوة.. افتحي شوفيها 💌` / `سيبتلك كلمة حلوة.. افتح شوفها 💌`), and request subtypes (`hug`, `kiss`, `cheer_up`, `im_here`, `thinking_of_you`, `good_night`, `accepted`, `declined`).

2. **First-Person Egyptian Copy, Rounded Arabic Typography & Role-Filtered Activities**
   - Registered `BalooBhaijaan2` rounded Arabic font (`assets/fonts/BalooBhaijaan2.ttf`, SIL OFL) across Flutter and Android `assets/fonts/`.
   - Rewrote 236 AR/EN ARB keys (48 `_girl` twins + 140 neutral, 0 `_boy`) into direct first-person voice, updated `preset_free_label` to `فاضي`/`فاضية`, and added `ActivityId.forAvatar(...)` so Mohamed sees `في محل العطور` & `شغال برمجة` while Tasbeeh sees `في الجامعة`, `شغالة برمجة`, `بكتب واجبات`, and `بنضّف البيت`.

3. **Slow Intimate Moments, Instant Skip & Richer App Motion**
   - Extended `accept` interaction moments to `11.2s` (`reject` `3.2s`, `request` `2.4s`, Reduce Motion `3.5s`) and added an instant `تخطي` (`Skip`) button (`ValueKey('moment_skip_button')`).
   - Added `sparkles.json` Lottie (8 total assets in `assets/lottie/`), mapped `upset` → `cloud.json`, added Hero Speech Bubble beside note sender (`< 6h`), `FloatingFeedbackBurst`, enhanced `SyncMagicConnector`, and `NoteSpeechBubble` in Home + Android Canvas Widget (`25` payload keys in `CONTRACTS.md` §6, `BetweenUsWidgetHelper.kt`).
   - Fixed a live UI overlap spotted on the pinned `4×2` Android Canvas widget (`BetweenUsWidgetHelper.kt`): replaced the overhead bubble placement with a side-pointing speech bubble (`drawSideSpeechBubble` for Medium widget, compact `drawTopSpeechBubble` headroom for Small widget) positioned in the upper-center sky gap beside the sender's head with zero face overlap.

4. **All 13 Batch-2 3/4-to-Waist-Up Character Scenes & 29-Scene Asset Pipeline**
   - Expanded `docs/art/ART_PROMPTS.md` and `test/unit/day11_art_prompts_guard_test.dart` to `25 core + 4 gestures = 29` scenes, updating `girl_relaxing_happy.png` cushion from lavender (`#9681D9`) to calm teal (`#2C7B91`) + royal-blue book (`#3365CA`) so furniture never shares hues with her hijab or sweater.
   - Completed **all** remaining Batch-2 scenes (`boy_base`, `girl_base`, `boy_relaxing_happy`, `girl_relaxing_happy`, `girl_break_sad` alongside earlier `boy_at_work_normal`, `boy_coding_normal`, `boy_break_happy`, `girl_at_work_normal`, `girl_working_normal`, `girl_coding_normal`, `girl_homework_normal`, `girl_break_happy`), converted all 5 new portraits via flood-fill transparency, saved permanently under `assets/characters/source/`, and synced all 29 scenes via `dart run tool/sync_character_assets.dart`.

5. **Ink-Bounded Zero-Bleed Multi-Piece Masks, Expanded Tactile Haptics & Unstretched Canvas Widget**
   - Replaced flat pixel thresholding in `tool/build_outfit_masks.dart` for `girl_hijab` and `girl_top` with **Ink-Bounded Region Growing + Spatial Anchors + Enclosed Hole Closing**, fixing `together_studying` face overlap, two-tone hijab neck/tail cutoffs, cream sweater beige crease halos inside dark recolors (`Charcoal`/`Teal`), and wooden chair/desk/cushion/cloud exclusions across all 29 scenes.
   - Added automated chair/desk/cushion/cloud/hand anti-bleed + crown-to-tail hijab regression assertions in `test/unit/day14_outfit_recolor_test.dart`, verifying Gate 0 max overlap `0.35% <= 0.50%` across all 29 scenes' Flutter & Android masks.
   - Added `<uses-permission android:name="android.permission.VIBRATE" />` and created `lib/shared/utils/app_haptics.dart` (`heartbeat`, `hugEmbrace`, `kissFlutter`, `celebrate`, `confirm`, `gentleDecline`, throttled `sliderTick`, cancelable handles on `dispose`) wired across `HomeScreen`, `OutfitColorSheet`, `InteractionMomentStage`, `InteractionsSection`, `LittleNotesSection`, `SweetJarScreen`, and `WelcomeEnvelopeScreen`, covered by `test/unit/day14_haptics_test.dart`.
   - Fixed Android widget stretch & tall-widget balance (`between_us_widget_medium.xml` / `small.xml` `scaleType="fitCenter"`, unified `@drawable/between_us_widget_bg`, orientation-aware transparent Canvas dimensions in `BetweenUsWidgetHelper.kt`, centered stage & `width * 0.40` scaling, and `heartCy` clearance below side speech bubbles).

---

## Verification Evidence

- **Static Analysis & Asset Sync:**
  - `flutter analyze --no-pub` → `No issues found!`
  - `dart run tool/sync_character_assets.dart --dry-run` → `✓ 29 scenes validated`
- **Automated Tests:**
  - `flutter test --no-pub test/unit test/widget_test.dart test/widget` → **All tests passed!** (covering `day14_outfit_recolor_test.dart` Gate 0 precision + recall + anti-bleed + `OutfitRecolorService.loadRecolored` runtime pixel assertions across all 29 scenes, plus `day14_haptics_test.dart` and `day11_art_prompts_guard_test.dart`).
- **Release APK & Resources:**
  - `flutter build apk --release --dart-define-from-file=.env` → `√ Built build\app\outputs\flutter-apk\app-release.apk (70.2MB)`
  - `resources.arsc` inspection → **25/25** core drawables present.
- **Live Two-Device Verification (`RMX2170` `326b22a7` Girl/Tasbeeh + `emulator-5554` Boy/Mohamed; final Release APK installed on both devices):**
  - **Multi-Piece Outfit Recoloring & Zero-Bleed Proof:** Applied `#D96B98` Soft Rose hijab (uniform from crown to chest scarf tail), `#2C7B91` Calm Teal sweater (smooth zero beige crease halo), and `#1F6F5B` Emerald skirt on `RMX2170`; visually confirmed live inside `OutfitColorSheet` (`girl_relaxing_happy` calm-teal cushion & blue book 100% untouched) and live bidirectional Realtime sync onto `emulator-5554`.
  - **Desk/Chair/Cloud Zero-Bleed & Batch-2 Scenes Live:** Switched live on `RMX2170` through `girl_studying_normal` (wooden chair & desk untouched), `girl_coding_normal` (`شغالة برمجة`, wooden desk & laptop untouched), `girl_break_happy`, `girl_break_sad` (floating cloud & purple mug untouched), and observed `boy_relaxing_happy`, `girl_working_normal`, `boy_at_work_normal`, `girl_homework_normal`.
  - **Notes Bubble + Recolored Hug Gesture + Skip:** Verified fresh Little Note Speech Bubble + live Hug/Kiss gesture scenes with recolored outfits + instant `تخطي` (`Skip`) dismissal.
  - **Pinned Unstretched Tall Canvas Widget (`id=30`) Live on `RMX2170` Launcher:** Visually confirmed `1:1` round availability dots & natural character proportions (`fitCenter`), vertically centered balance inside tall resized cell, enlarged clear portraits (`boy_relaxing_happy` + recolored `girl_break_sad`), `BalooBhaijaan2` typography, and earlier verified side-pointing Speech Bubble clearance (`0 face overlap`).
  - **Clean State & Logs:** Exercised presets, swatches, and slider ticks live; reset both accounts back to default outfit colors cleanly via UI and confirmed restore live on both devices; `adb logcat` showed zero crashes and zero `TransactionTooLargeException`; deleted temporary screenshots/contact sheets locally and on `/sdcard/`.

---

## Unverified / Pending Items (Reported Honestly)

1. **Device Mechanics Outside ADB Visual Check:** Subjective physical feel/strength of the haptic vibration waveforms across Android/iOS motors, finger-drag resize gesture (`onAppWidgetOptionsChanged`) on `RMX2170`, and killed-app FCM lock-screen delivery were not exercised in this automated interactive run.
2. **Other Pre-Existing Owner/Env Items:** `iOS` build & `WidgetKit` remain **unverified** (no Mac/iPhone); Release APK remains **`debug-signed release`** (`no android/key.properties`); Supabase Auth **Confirm email** + leftover `qa.*@gmail.com` QA accounts require owner action before public launch.
