# Day 8 Report — Selective Notifications, FCM Push & Privacy Controls

**Date:** 2026-12-01  
**Agents Executed (Sequential):** Orchestrator → `backend-agent` → `flutter-agent` → `qa-agent`  
**Status:** ✅ Day 8 Landed (59 unit/widget tests + live Day 8 Supabase test + Debug APK + `RMX2170` install pass; live FCM push delivery pending single-line `FIREBASE_SERVICE_ACCOUNT` secret fix)

---

## 1. Scope Completed

### Backend (`supabase/functions/push-dispatch/index.ts`)
- Reviewed `notification_preferences` and `device_tokens` schemas & RLS policies (`20261130000100_init_tables.sql`, `20261130000200_rls_policies.sql`): user-owned isolation (`user_id = auth.uid()`), verified via live tests.
- Built & deployed `push-dispatch` (`npx --yes supabase functions deploy push-dispatch --no-verify-jwt --yes` on `ustm`):
  - Authenticates caller via `supabase.auth.getUser()`, resolves paired partner server-side from `couples`.
  - Respects partner's selective `notification_preferences` (`notes_enabled`, `interactions_enabled`, `status_notifications_enabled`) independently of `availability_id`.
  - Never puts raw private note text or hidden activity on lock screen (`visibility: "PRIVATE"`, warm generic Arabic copy).
  - Targets Android `device_tokens` (`platform = 'android'`) via FCM HTTP v1 (`RS256` OAuth2 token from `FIREBASE_SERVICE_ACCOUNT` secret) and cleans up `UNREGISTERED` / `404` tokens.

### App Core & UI (`flutter-agent`)
- Added `firebase_core: ^5.2.0` + `firebase_messaging: ^17.1.0`, configured `com.google.gms.google-services:4.4.2` in Gradle (`android/app/google-services.json` kept gitignored), and added `POST_NOTIFICATIONS` permission in `AndroidManifest.xml`.
- Created `NotificationPreferences` model, `NotificationsRepository`, `notificationPrefsProvider`, `deviceTokenProvider`, and `PushMessagingService` (registers Android FCM tokens via `register()`/`onRegistered`, explicitly skips remote push on iOS per `ADR-ENV-03`).
- Built `NotificationsScreen` (`/notifications`) with 3 selective toggles independent of Availability + Android/iOS channel status notice.
- Added `/notifications` link and Privacy Pause toggle (`hide_activity`) in `SettingsScreen` backed by existing ADR-ENV-07 DB redaction.
- Built `InAppBannerOverlay` & `InAppBannerDeduplicator` wired to Realtime `messagesProvider`, `interactionsProvider`, and `partnerStatusProvider` on `HomeScreen` with gentle haptics and Emotional UX.

---

## 2. QA Report — Day 8

### Tests Run (`TEMP`/`TMP` on `F:\dev\us\build\.tmp`)
- `flutter analyze`: **`No issues found! (ran in 6.0s)`**
- `flutter test test/unit test/widget_test.dart test/widget`: **59 passed, 0 failed** (incl. `day8_notifications_and_privacy_test.dart` & `day8_notifications_widget_test.dart` covering `NotificationPreferences`, Android-only FCM vs iOS skip per `ADR-ENV-03`, `InAppBannerDeduplicator`, `NotificationsScreen`, `hide_activity` toggle, and live Realtime In-App banner).
- `flutter test test/integration/day8_live_supabase_test.dart --dart-define-from-file=.env`: **1 passed, 0 failed** (`57s`) — verified:
  - `notification_preferences` & `device_tokens` RLS isolation between Account A and Account B
  - `hide_activity` DB redaction (`get_partner_status` returns `'relaxing'` & `activity_expires_at: null`; direct `SELECT` blocked)
  - Deployed `push-dispatch` preference gating (`dispatched: false, reason: 'preference_disabled'`)
  - Live `FIREBASE_SERVICE_ACCOUNT` parsing check returned `reason: firebase_secret_invalid_format, parse_hint: len=1,c0=123,c1=0` (truncated at first newline in Supabase Dashboard secret input).
- `flutter build apk --debug --dart-define-from-file=.env`: **Succeeded** (`205.6s`, after restarting Gradle daemon cleanly).
- `adb -s 326b22a7 install -r --user 0 build\app\outputs\flutter-apk\app-debug.apk`: **Succeeded** (`Performing Streamed Install / Success`).

### Unverified / Pending User Action
- **Android FCM End-to-End Delivery:** ⚠️ **Unverified pending secret re-upload** — `FIREBASE_SERVICE_ACCOUNT` in Supabase Edge Function Secrets currently stored only 1 character (`{`) because multi-line JSON got truncated on paste. Re-save it as minified **single-line JSON** (or via `npx supabase secrets set FIREBASE_SERVICE_ACCOUNT=...`) and re-test live push on `RMX2170`.
- **iOS APNs / In-App & Local:** ⚠️ **Deferred / Unverified on Windows** per `ADR-ENV-03` (pending Apple credentials & Day 10 iOS check).
