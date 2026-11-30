# Day 2 Report — 3D Status System, Realtime & ADR-ENV-07

**Date:** 2026-11-30  
**Agents Executed (Sequential):** Orchestrator → `qa-agent` (Day 1 E2E finish) → `backend-agent` → `flutter-agent` → `qa-agent`  
**Status:** ✅ Day 2 Complete (All unit, widget, live Supabase Realtime/ADR-ENV-07 tests, APK build, and `RMX2170` APK install/launch verified)

---

## 1. Scope Completed

### Day 1 Live 2-Account E2E Closure
- With `Confirm email` temporarily disabled in Supabase Cloud, ran [`test/integration/day1_live_supabase_test.dart`](file:///f:/dev/us/test/integration/day1_live_supabase_test.dart) against live Supabase project `ustm`:
  - `anon` RLS/RPC rejection verified across all 8 tables.
  - 2 independent accounts signed up, created profiles (`boy` + `birth_date`, `girl` + `null`), created couple + invite code, redeemed code, verified 3rd intruder account rejected, verified cross-account RLS isolation, unpaired, and cleaned up all test accounts via `delete_user_account`.

### Backend (`backend-agent`) — ADR-ENV-07
- Added and pushed [`supabase/migrations/20261130000400_adr_env_07_hide_activity_redaction.sql`](file:///f:/dev/us/supabase/migrations/20261130000400_adr_env_07_hide_activity_redaction.sql) via `npx --yes supabase db push --remote --include-all --yes`:
  - Tightened `user_statuses` SELECT RLS policy (`user_statuses_select_self_or_visible_partner`) so direct `SELECT` / Realtime queries by partner cannot read raw `activity_id` when `profiles.hide_activity = true`.
  - Added `SECURITY DEFINER` RPC `public.get_partner_status()` returning `'relaxing'`, `activity_expires_at = NULL`, and `note = NULL` when partner has `hide_activity = true`, while preserving real `mood_id` and `availability_id`.
  - Added `SECURITY DEFINER` RPC `public.upsert_my_status(...)` for atomic 3D partial updates (omitted dimensions never overwritten).
  - Added `public.profiles` to `supabase_realtime` publication so `hide_activity` toggles notify the partner.

### Flutter App Core (`flutter-agent`) — Day 2 Scope Only
- **Models & Helpers:** `UserStatus` (`lib/data/models/status_model.dart`), `ExpirationHelper` (`lib/core/utils/expiration_helper.dart`), `TimestampFormatter` (`lib/core/utils/timestamp_formatter.dart`), `QuickPresetId` (`lib/core/constants/quick_presets.dart`).
- **Offline Storage & Sync:** `LocalStatusStorage` (`lib/data/datasources/local_storage.dart`), `StatusRepository` (`lib/data/repositories/status_repository.dart`).
- **State & Realtime:** `UserStatusNotifier` / `userStatusProvider` (`lib/providers/user_status_provider.dart`), `partnerStatusProvider` (`lib/providers/partner_status_provider.dart`), `characterSceneProvider` (`lib/providers/character_scene_provider.dart`).
- **Home UI & Widgets:** `HomeScreen` (`lib/features/home/presentation/home_screen.dart`), `QuickPresetsBar` & `DimensionChipSelector` (`lib/features/home/presentation/widgets/status_selectors.dart`), `AvailabilityBadge` (`lib/shared/widgets/availability_badge.dart`), plus Arabic/English ARB strings (`app_messages_ar.arb`, `app_messages_en.arb`).

---

## 2. QA Report — Day 2

### Tests Run (Actual Output)
- `flutter analyze`: **No issues found! (ran in 7.3s)**
- `flutter test test/unit test/widget_test.dart test/widget`: **18 passed, 0 failed**:
  - 6 tests in `test/unit/domain/day2_status_logic_test.dart` (lazy expiration durations + preserving mood/availability, warm timestamps + >6h stale check, 3D dimension independence, `QuickPresetId.atWork`, offline cache & reconnect flush)
  - 7 tests in `test/unit/domain/models_and_contracts_test.dart`
  - 2 widget tests in `test/widget_test.dart`
  - 3 widget tests in `test/widget/home_status_test.dart` (Arabic RTL rendering of 3D selectors, 4 presets, partner status, warm timestamps, tap update)
- `flutter test -j 1 test/integration/day1_live_supabase_test.dart test/integration/day2_live_supabase_test.dart --dart-define-from-file=.env`: **3 passed, 0 failed** (`00:56 +3: All tests passed!`) — verified live against `ustm` Supabase Cloud:
  - Day 1 `anon` RLS/RPC rejection & 2-account signup/pairing/3rd-member/RLS/cleanup
  - Day 2 partial updates (`upsert_my_status`), Supabase Realtime `postgres_changes` delivery, and ADR-ENV-07 `hide_activity` DB-level redaction (direct `user_statuses` query blocked by RLS + `get_partner_status()` returns `relaxing` & `null` expiry while keeping `mood_id`/`availability_id`)
- `flutter build apk --debug --dart-define-from-file=.env`: **Succeeded** (`√ Built build\app\outputs\flutter-apk\app-debug.apk`, `88.1s`)

### Device Testing & Honest Limitations
- **Real Android Device (`RMX2170` / `326b22a7`, Android 12 API 31):**
  - Day 2 APK installed cleanly (`Performing Streamed Install / Success`) and launched (`PID=10654`).
  - ⚠️ Automated `flutter test integration_test/...` over ADB VM-service still hung after APK install on `RMX2170` (ColorOS ADB VM attach restriction); live Supabase + Realtime + ADR-ENV-07 E2E tests were therefore executed via `flutter test` against live Supabase Cloud (`3/3 passed`), and HomeScreen UI was verified in widget tests + APK install/launch on `RMX2170`.
  - ⚠️ Interactive 2-device manual tap testing on two physical phones simultaneously is deferred until Mohamed tests with two accounts on his devices.
- **Host Disk Note:** Host `C:` drive had `0.47 GB` free (`TEMP`/`TMP` redirected to workspace `.tmp` during test runs and removed before commit).
- **Supabase Auth Note:** Remember to re-enable **Confirm email** in Supabase Dashboard before production release.
- **iOS:** Unverified on Windows (pending Day 10 Codemagic / iPhone).
