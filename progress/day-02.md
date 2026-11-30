# Day 2 Report — 3D Status System, Realtime Sync & ADR-ENV-07

**Date:** 2026-11-30  
**Agents Executed (Sequential):** Orchestrator → `qa-agent` (Day 1 2-account E2E completion) → `backend-agent` → `flutter-agent` → `qa-agent`  
**Status:** ✅ Day 2 Complete (All unit/widget & live Supabase tests pass; APK installed on RMX2170)

---

## 1. Scope Completed

### Day 1 Live 2-Account E2E Closure
- With `Confirm email` temporarily disabled on Supabase Auth, `test/integration/day1_live_supabase_test.dart` ran against live Supabase Cloud (`ustm` / `fpebzeokqccvtftqxzrq`) and **passed 2/2**:
  - Account A & Account B signed up independently, created profiles (`boy` with `birth_date`, `girl` with `null`), created couple, redeemed invite code.
  - Account C rejected when trying to join as 3rd member and blocked by RLS from reading `couples` and `profiles`.
  - Clean `unpair_couple` + `delete_user_account` cleanup for all 3 test accounts.

### Backend (`backend-agent`)
- Applied `supabase/migrations/20261130000400_adr_env_07_hide_activity_redaction.sql` directly to linked production Supabase project `ustm` via `npx --yes supabase db push --remote --include-all --yes`:
  - **ADR-ENV-07 DB-Level Redaction:** Updated `user_statuses` SELECT RLS policy (`user_statuses_select_self_or_visible_partner`) so partners cannot directly query `user_statuses` rows when `profiles.hide_activity = true`, and added `SECURITY DEFINER` RPC `public.get_partner_status()` returning `activity_id = 'relaxing'`, `activity_expires_at = NULL`, and `note = NULL` while preserving real `mood_id` and `availability_id`.
  - **Atomic 3D Partial Updates:** Added `SECURITY DEFINER` RPC `public.upsert_my_status(...)` so updating one dimension never overwrites the other two.
  - Added `public.profiles` to `supabase_realtime` publication so `hide_activity` toggles notify partner clients.

### Flutter App (`flutter-agent`)
- **Constants, Models & Helpers:**
  - `lib/core/constants/quick_presets.dart` (4 locked Quick Presets: `sleeping`, `studying`, `atWork`, `freeForYou`)
  - `lib/core/utils/expiration_helper.dart` (Computed Lazy Expiration + `StatusLabelHelper`)
  - `lib/core/utils/timestamp_formatter.dart` (warm relative copy: `لسه دلوقتي`, `من X دقايق`, `من X ساعات`, muted stale > 6h `time_stale_indicator`)
  - `lib/data/models/status_model.dart` (`UserStatus` + `effectiveActivityAt()`)
  - `lib/data/datasources/local_storage.dart` (`SharedPreferences` offline cache & pending sync queue)
  - `lib/data/repositories/status_repository.dart` (`upsert_my_status`, `get_partner_status`, Realtime `postgres_changes` on `user_statuses` + `profiles`)
- **Providers & UI:**
  - `lib/providers/user_status_provider.dart` (independent `updateActivity`, `updateMood`, `updateAvailability`, `applyPreset`, offline fallback & reconnect flush)
  - `lib/providers/partner_status_provider.dart` (cached initial emit + `get_partner_status()` + Realtime subscription)
  - `lib/providers/character_scene_provider.dart` (uses `effectiveActivityAt()` + `moodId`)
  - `lib/shared/widgets/availability_badge.dart` (separate UI indicator pill, never baked into art)
  - `lib/features/home/presentation/widgets/status_selectors.dart` & `lib/features/home/presentation/home_screen.dart` (4 Quick Presets + 3 independent selectors + 1-min expiration ticker + `AppLifecycleListener` reconnect flush + offline banner)
  - Updated Arabic/English ARB strings and regenerated `app_localizations*.dart`.

---

## 2. QA Report — Day 2

### Tests Run (After Final Code Edit)
- `flutter analyze`: **No issues found! (ran in 6.5s)**
- `flutter test test/unit test/widget_test.dart test/widget`: **18 passed, 0 failed**
  - Day 2 unit tests (`test/unit/domain/day2_status_logic_test.dart`): Computed lazy expiration durations & post-expiry fallback preserving mood/availability, warm `TimestampFormatter` (<1m, min, hours, >6h stale), `UserStatusNotifier` 3D independence, Quick Presets, offline cache & reconnect flush.
  - Day 1 unit tests (`test/unit/domain/models_and_contracts_test.dart`): 7 tests.
  - Widget tests (`test/widget_test.dart`, `test/widget/home_status_test.dart`): `CharacterRenderer`, `LoginScreen` AR/EN, `CharacterSelectScreen`, `HomeScreen` 3D selectors/presets in Arabic RTL.
- `flutter test test/integration/day1_live_supabase_test.dart test/integration/day2_live_supabase_test.dart --dart-define-from-file=.env`: **3 passed, 0 failed**
  - Verified live Supabase Realtime `PostgresChangeEvent.insert` & `PostgresChangeEvent.update` delivery between 2 paired accounts.
  - Verified partial update (`break` preserves `missing_you` & `reply_later`).
  - Verified **ADR-ENV-07**: when Account A sets `hide_activity = true`, Account B's direct `user_statuses` SELECT returns `[]`, while `get_partner_status()` returns `activity_id = 'relaxing'`, `activity_expires_at = null`, keeping `mood_id` & `availability_id`; when toggled back `false`, real `break` returns.
- `flutter build apk --debug --dart-define-from-file=.env`: **Succeeded** (`√ Built build\app\outputs\flutter-apk\app-debug.apk`, 52.9s).

### Device & Host Observations (Honest)
- `RMX2170` (`326b22a7`, Android 12): `adb install -r build\app\outputs\flutter-apk\app-debug.apk` **Succeeded**, `adb shell am start -W -n com.betweenus.between_us/.MainActivity` returned `Status: ok / Complete`. However, `pidof com.betweenus.between_us` returned empty right after (likely lock screen / ColorOS background restriction), so interactive two-device UI tapping of the Day 2 Home screen on physical hardware remains **unverified visually** (all logic, Realtime, and DB redaction were verified via automated live Supabase & widget tests).
- Host `C:` drive had only `0.37 GB` free (`errno = 112` when Flutter wrote to default `C:\...\Temp`), so `TEMP`/`TMP` was redirected to `F:\dev\us\build\.tmp` during test runs and cleaned up afterward.
- `iOS`: Unverified on Windows (pending Day 10 Codemagic / iPhone).
