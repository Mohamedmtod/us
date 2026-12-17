# Day 15 Report — Interactive Animated Home-Screen Widget (`ADR-ENV-20`) + Live Two-Device Verification

**Date:** 2026-12-16
**Scope:** Implement `ADR-ENV-20` (Interactive Accept/Decline buttons directly on Android Home-Screen Widget, HD 2-frame `<ViewFlipper>` gesture & warm-interaction animations, native crisp Arabic moment badge, background FCM -> Widget sync, and stronger unit/structural/live E2E verification).

---

## Implemented Changes

1. **Frozen Contracts (`docs/DECISIONS.md` & `docs/CONTRACTS.md`):**
   - Added `ADR-ENV-20` and extended `CONTRACTS.md §6` widget payload contract from `25` to `31` keys (`pending_request_id`, `pending_request_variant`, `active_moment_type`, `active_moment_variant`, `active_moment_status`, `active_moment_expires_at`). Zero DB schema changes.
2. **Backend Push Data Payload (`supabase/functions/push-dispatch/index.ts`):**
   - Deployed `push-dispatch` to production project `ustm` (`fpebzeokqccvtftqxzrq`).
   - Added `case "rejected":` alongside `case "declined":`, and included `interaction_id`, `interaction_type`, `variant`, and `status` in FCM `message.data`.
3. **Flutter Payload, Background FCM & Interactivity Callback:**
   - Extended `WidgetPayloadBuilder` (`lib/features/widget_sync/data/home_widget_service.dart`) to `31` keys with `3`-minute `activeMoment` TTL.
   - Added `activeWidgetMomentProvider` (`lib/providers/interactions_provider.dart`) and wired it in `widgetPayloadProvider` (`lib/providers/widget_payload_provider.dart`).
   - Implemented `lib/features/widget_sync/data/widget_background_handler.dart` (`buildWidgetUpdatesFromFcmData`, `applyFcmDataToWidget`, `firebaseMessagingBackgroundHandler`, `widgetInteractivityCallback`) and registered hooks in `lib/main.dart`.
   - Passed `interactionId`, `interactionType`, `variant`, `status` from `interactions_section.dart` and `interaction_request_banner.dart` via `NotificationsRepository.dispatchPush`.
4. **Android Native Interactive Animated Widget:**
   - Added pill/dismiss drawables (`widget_btn_accept_bg.xml`, `widget_btn_decline_bg.xml`, `widget_btn_dismiss_bg.xml`).
   - Updated `between_us_widget_medium.xml` and `between_us_widget_small.xml` with `widget_anim_flipper` (2 HD frames, `flipInterval="620"`), native vector-crisp `widget_moment_badge`, `widget_request_actions` (`قبول 🤍` primary first + `مش دلوقتي`), and `widget_btn_dismiss_moment` (`✕`).
   - Implemented `BetweenUsWidgetActionReceiver.kt` (immediate SharedPreferences update + `updateAllWidgets` + `HomeWidgetBackgroundWorker.enqueueWork`) and registered it alongside `HomeWidgetBackgroundReceiver` in `AndroidManifest.xml`.
   - Updated `BetweenUsWidgetHelper.kt` (`4/4` gesture `R.drawable.*` mappings, `loadAndRecolorTogether`, `renderMomentFrameBitmap` capped at `MAX_ANIM_FRAME_BYTES = 420_000`, gender-aware `pendingRequestLabel` & `momentBadgeText`, `actionsReserved` spacing, and `scheduleNearestExpiration`).
5. **Stronger Automated Tests:**
   - Updated `test/unit/domain/day5_widget_sync_test.dart` (`31` keys) and `test/unit/day12_phase1_fixes_test.dart` (checks `gestureKeys` static `R.drawable.*` references).
   - Updated `dispatchPush` override signatures in `test/helpers/screen_harness.dart` and 7 test files.
   - Created `test/unit/day15_widget_interactions_test.dart` covering 31-key payload + 3m TTL, `buildWidgetUpdatesFromFcmData`, and native Kotlin/XML/Manifest structural guards.

---

## Verification Evidence

### Automated Checks (All Re-Run After Final Edit)
- `flutter analyze --no-pub` → **No issues found!**
- `dart run tool/sync_character_assets.dart --dry-run` → **✓ 29 scenes validated**
- `flutter test --no-pub test/unit test/widget_test.dart test/widget` → **270/270 All tests passed!**
- Release APK `build/app/outputs/flutter-apk/app-release.apk` (`70.5MB`, `debug-signed release`) `resources.arsc` check → **`manifest=29 found_in_arsc=29`**, `missing: []`, `widget_btn_{accept,decline,dismiss}_bg` bundled.

### Live Two-Device Verification (`RMX2170` `326b22a7` Girl + `emulator-5554` Boy)
1. **Home Screen UI (`RMX2170` & `emulator-5554`):** Verified live layout, gender-aware Egyptian copy, activity scenes, and custom outfits.
2. **Scenario 1 — Incoming Hug While Backgrounded:** Boy sent `حضن` -> `RMX2170` launcher widget updated via background FCM showing `"• طلب حضن 🫂🤍"` + `قبول 🤍` / `مش دلوقتي` cleanly with zero overlap.
3. **Scenario 2 — Accept Directly ON Widget (Pre-Polish + Final HD Re-Verify):** Tapping `قبول 🤍` on `RMX2170` launcher widget immediately switched to `<ViewFlipper>` animated `together_hug` + native crisp `"حضن دافي بينكم 🫂🤍"` + hearts/sparkles + `✕`, AND `HomeWidgetBackgroundWorker` persisted `accepted` to Supabase so `emulator-5554` displayed `Tasbeeh قبلت 🤍` + live `together_hug` takeover.
4. **Scenario 3 — Decline Kiss Directly ON Widget:** Boy sent cheek kiss -> `RMX2170` widget showed `"• بوسة (على الخد) 💋"` -> tapping `مش دلوقتي` switched widget to animated `together_sad` + `"مش دلوقتي، بس لسه بينكم 🤍"` and `emulator-5554` displayed `Tasbeeh مشغولة شوية دلوقتي، بس هتجيلك 🤍` + `together_sad`.
5. **Scenario 4 — Warm Interaction (`فرفش ✨`):** Boy sent `فرفش` -> `RMX2170` widget animated both characters with sparkles/hearts + `"فرفشي ✨ أنا جنبك"` + `✕`.
6. **Scenario 5 — Dismiss (`✕`) & Logcat Audit:** Tapping `✕` cleanly restored normal 1:1 widget; `adb -s 326b22a7 logcat -d` showed **zero** `TransactionTooLargeException` or `FATAL EXCEPTION`.

---

## Remaining / Honest Unverified Items
- **iOS Build & WidgetKit (`unverified`):** No Mac/iPhone in environment.
- **Physical / Edge Mechanics (`unverified` by script):** Killed-app cold FCM delivery after force-stop, manual finger-drag widget resize handle, and physical motor feel of `AppHaptics`.
- **Owner Pre-Launch Actions:** Re-enable **Confirm email** in Supabase Auth, purge `qa.*@gmail.com` test accounts in Studio SQL Editor, and optionally configure `android/key.properties` if distributing via Play Store (`app-release.apk` is `debug-signed release`).
