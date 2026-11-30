# Day 1 Report — Foundation, Backend & Pairing

**Date:** 2026-11-30  
**Agents Executed (Sequential):** Orchestrator → `backend-agent` → `flutter-agent` → `qa-agent`  
**Status:** ⚠️ Core & Backend Complete — Real Device (`RMX2170`) Installed & Launched; Automated `integration_test` Runner & 2-Account Confirmed Pairing Unverified (Honest Blockers Below)

---

## 1. Scope Completed

### Scaffold & Config
- `flutter create --org com.betweenus --project-name between_us --platforms=android,ios .` (Flutter `3.47.7`, Dart `3.13.5` — no SDK upgrade).
- Configured `pubspec.yaml` (`supabase_flutter`, `flutter_riverpod ^2.6.1`, `go_router`, `flutter_localizations`, `intl`, `shared_preferences`, `integration_test`) and `l10n.yaml`.
- Configured `lib/env_config.dart` using `--dart-define-from-file=.env` (with origin normalization for `SUPABASE_URL`).
- Updated `.gitignore` (`supabase/.temp/`, `supabase/.branches/`) and `.claude/settings.json` (allowing `npx supabase db push/migration/functions deploy`, denying `supabase db reset` / `npx supabase db reset`).

### Backend (`supabase/migrations/`)
Applied directly to linked remote Supabase project `ustm` (`fpebzeokqccvtftqxzrq`) via `npx --yes supabase db push --remote --include-all --yes`:
1. `supabase/migrations/20261130000100_init_tables.sql` — All 8 tables from `docs/CONTRACTS.md` (`profiles` incl. nullable `birth_date`, `couples` with max-2-member + single-active-couple enforcement, `user_statuses`, `messages`, `interactions`, `sweet_jar_notes`, `notification_preferences`, `device_tokens`), `updated_at` triggers, indexes, and Realtime publication.
2. `supabase/migrations/20261130000200_rls_policies.sql` — RLS enabled on all 8 tables, `SECURITY DEFINER` helpers (`is_couple_member`, `shares_couple_with`), column-protection trigger on `couples`.
3. `supabase/migrations/20261130000300_secure_rpcs.sql` — `SECURITY DEFINER SET search_path = public` RPCs matching `CONTRACTS.md`: `create_couple`, `generate_invite_code`, `redeem_invite_code`, `unpair_couple`, `delete_user_account` with strict `auth.uid()` caller checks and `authenticated`-only grants.

### Flutter App Core (`lib/`)
- `lib/core/constants/` (`activity_ids.dart`, `mood_ids.dart`, `availability_ids.dart`, `interaction_types.dart`)
- `lib/core/theme/` (`colors.dart`, `theme.dart` — Starry Twilight Dark/Light)
- `lib/core/localization/l10n/` (`app_messages_ar.arb`, `app_messages_en.arb`, generated `app_localizations.dart`)
- `lib/core/routing/routes.dart` (`GoRouter` routes matching `CONTRACTS.md`)
- `lib/data/models/` (`user_model.dart`, `couple_model.dart`) & `lib/data/repositories/` (`auth_repository.dart`, `profile_repository.dart`, `couple_repository.dart`)
- `lib/providers/` (`supabase_provider.dart`, `auth_provider.dart`, `couple_provider.dart`, `character_scene_provider.dart`, `locale_provider.dart`)
- `lib/features/authentication/` (`splash_screen.dart`, `login_screen.dart`, `signup_screen.dart`)
- `lib/features/profile/` (`display_name_screen.dart` incl. optional `birth_date`, `character_select_screen.dart`, `profile_screen.dart`, `settings_screen.dart`)
- `lib/features/pairing/` (`pairing_screen.dart` — Create couple + welcome message + invite code + Join with code)
- `lib/features/characters/presentation/character_renderer.dart` (3-tier fallback skeleton with `assets/characters/rendered/boy_base.png` & `girl_base.png` placeholders)
- `lib/features/home/presentation/home_screen.dart` (Day 1 paired home shell)

---

## 2. QA Report — Day 1

### Tests Run (After Final Code Edit)
- `flutter analyze`: **No issues found! (ran in 5.1s)**
- `flutter test test/unit test/widget_test.dart`: **11 passed, 0 failed** (enums, `UserProfile`/`Couple` models, 3-tier `CharacterSceneResolver`, `CharacterRenderer` widget, `LoginScreen` AR/EN, `CharacterSelectScreen` radio selection).
- `flutter test test/integration/day1_live_supabase_test.dart --dart-define-from-file=.env`: **1 passed, 0 failed** (live HTTPS connection to `ustm` Supabase project, verified `anon` receives empty `[]` on all 8 RLS-protected tables, `anon` insert into `profiles` rejected with `PostgrestException`, and `anon` calls to `create_couple` and `redeem_invite_code` rejected with `PostgrestException`).
- `flutter build apk --debug --dart-define-from-file=.env`: **Succeeded** (`√ Built build\app\outputs\flutter-apk\app-debug.apk`, 39.0s).

### Blockers & Unverified Items (Honest)
- ✓ **Real Android Device (`RMX2170` / `326b22a7`, Android 12 API 31):** Installed `app-debug.apk` built with `--dart-define-from-file=.env`, launched via `adb shell am start -n com.betweenus.between_us/.MainActivity` (`PID 10717`), verified `***** Supabase init completed *****` in `logcat`, and verified `LoginScreen` rendered cleanly in Arabic RTL via `adb exec-out screencap`.
- ⚠️ **Automated `flutter test integration_test/...` / `flutter run` VM Service attach on `RMX2170`:** Failed with `Connection closed before test suite loaded` after APK install (common on ColorOS/Realme unless "Disable permission monitoring" / port-forwarding is allowed in Developer Options). Workaround: `flutter build apk --debug --dart-define-from-file=.env` + `adb install` + `adb shell am start` works cleanly.
- ❌ **Android Emulator (`Pixel_8_Edited_API_36`) failed to launch:** Host drive `C:` has only `0.47 GB` free space, causing `FATAL | Your device does not have enough disk space to run avd: Pixel_8_Edited_API_36`.
- ⚠️ **Live 2-account `signUp` + pairing E2E blocked by Email Confirmation:** Initial live test call to `auth.signUp` succeeded over HTTPS but returned `session == null` because **Confirm Email** is enabled in the Supabase Cloud Auth settings. Authenticated 2-account pairing & cross-account RLS isolation remain **unverified live** until either Confirm Email is disabled for dev testing in Supabase Dashboard or 2 real confirmed email accounts are tested manually on `RMX2170`. (Note: that initial test left one unconfirmed synthetic user `qa.day1.a.*@gmail.com` in `auth.users`.)
- ⚠️ **`.env` `SUPABASE_URL` note:** URI metadata check showed `SUPABASE_URL` in `.env` had `/rest/v1/` appended; `EnvConfig.supabaseUrl` now normalizes to `uri.origin`, and user should trim `.env` to the bare `https://<project>.supabase.co` URL.
- ❓ **iOS:** Unverified on Windows (pending Day 10 Codemagic / iPhone).

### Verification Status
- ✓ Static analysis (`flutter analyze`) clean
- ✓ Unit & widget tests (11/11) passed
- ✓ Android Debug APK built with `--dart-define-from-file=.env` & verified running on real Android device (`RMX2170` / Android 12)
- ✓ Supabase migrations applied to production linked project `ustm` + live `anon` RLS/RPC rejection verified
- ⚠️ Automated `integration_test` runner on `RMX2170` (`Connection closed before test suite loaded`) & 2-account confirmed pairing flow **unverified** (ColorOS VM attach + Supabase Auth email confirmation enabled)
