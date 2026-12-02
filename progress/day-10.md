# Day 10 Report — Design System, Central Diagnostics, Release Readiness

**Date:** 2026-12-02  
**Status:** 🟡 **`day-10-ready`** (not `day-10-done`): one required step is blocked (see "Blocked / needs the owner") and iOS/widgets remain unverified.

---

## 1. Delivered

### Visual polish (committed in `3f979ad`)
- `StarryTokens` ThemeExtension (backdrop, glass surfaces, 1px translucent borders, text, errors, availability, ambience tints) derived from the locked palette; screens no longer reference palette or hardcoded colors; ambience uses palette-derived tints.
- 8/12/16/24 spacing scale, 16px radii, 48dp targets, restrained elevation. Status-bar icons follow the theme (they were white on the Light page).
- Tests: measured WCAG contrast (text ≥ 4.5:1, controls/status dots ≥ 3:1) across every ambience backdrop in both themes; design-system guards (no hardcoded colors, no off-scale spacing/radii); a 76-case responsive matrix (19 screen variants × AR/EN × Dark/Light at 375px/1.6× with long Arabic/emoji text, 48dp targets, direction). Meta-tests prove the helpers are not vacuous.

### Central diagnostics (ADR-ENV-14)
- ADR-ENV-14 added to `docs/DECISIONS.md`, entry added to `docs/CONTRACTS.md` **before** any code (CLAUDE.md protocol).
- Migration `supabase/migrations/20261202000100_adr_env_14_app_error_logs.sql`: `app_error_logs` (RLS on, forced, **no** SELECT/UPDATE/DELETE policy, no privileges for `anon`/`authenticated`), `report_client_error(...)` (SECURITY DEFINER, `auth.uid()` only, enum + size validation, allowlisted scalar context, 60/hour/user rate limit that silently no-ops, opportunistic 30-day purge), `pg_cron` daily purge when available, newest-first indexes.
- Client `AppDiagnostics` (`lib/core/diagnostics/`): sanitizer (e-mails, JWTs, bearer/credentials, UUIDs, invite codes, long tokens, URL queries, Postgres-echoed values, long numbers), bounded stack (≤ 40 lines/4000 chars), allowlisted context, de-duplication (5 min), local queue (50 events, 7-day TTL) persisted in `shared_preferences`, flush after sign-in / on resume / after each record when signed in, **never throws or blocks**. Global hooks for Flutter + platform errors and bootstrap failures; explicit reports from auth, pairing, notes, gestures, Sweet Jar, notification prefs, onboarding, splash routing, push-token registration, status sync and widget sync.
- Tests: 22 unit tests (sanitization, no-secret guarantee on the serialized RPC payload, content-free field set, queue cap/TTL/persistence/ordering/failure/dedupe, non-blocking failure of storage/sink/session/route getter, pubspec version guard, global hooks) + opt-in live RLS test (`day10_diagnostics_live_test.dart`).

### Release readiness
- Android release audit — **found and fixed** a release-breaking defect: `INTERNET` was only in the debug/profile manifests, so a release APK could not reach Supabase. Also: app label "Between Us", `allowBackup=false`, optional `android/key.properties` signing (git-ignored; debug-key fallback documented), `.gitignore` entries.
- Release APK built (`flutter build apk --release`, 61.4 MB), installed on RMX2170, not debuggable, launches and reaches Supabase (invalid-credentials error returned and shown in Arabic).
- `codemagic.yaml`: pinned Flutter 3.47.7, `mac_mini_m2`, unsigned IPA, secrets via variable group (YAML syntax validated with js-yaml; **never executed**; `xcode: 16.4` pin unverified).
- iOS static review documented: widget extension not in the Xcode project, no `betweenus://` scheme, push deferred.
- `docs/RELEASE_CHECKLIST.md` created (gates, Supabase steps, the exact diagnostics SQL queries, Android/iOS install, limitations, secret audit, V3 list).

## 2. Defects found by real-device checks and fixed (all with tests)
| Defect | Found by | Fix |
|---|---|---|
| Release APK had no `INTERNET` permission | Release config audit | Added to main manifest |
| Push token registered **before** the profile row exists → `device_tokens_user_id_fkey` violation; new users got no push until restarting the app | Diagnostics queue read from the phone | Registration waits for the profile; verified: a fresh account registers its token right after onboarding without restart. Test fails without the fix |
| Operation names like `push.register_token.upsertDeviceToken` were rewritten to `<token>` | Same | Operations/routes are sanitized as identifiers |
| Sanitizer left a stray `<redacted>`; TTL purge at load was not persisted; concurrent `flush()` returned early | New unit tests | Reordered rules, persisted purge, coalesced flushes |
| Birth-date tile / Home greeting overflow; avatar swallowed taps (earlier in the day) | Responsive matrix / device | See `progress/day-09.md` |

## 3. Verification
- `flutter analyze`: **No issues found.**
- `flutter test test/unit test/widget_test.dart test/widget`: **210 passed, 0 failed.**
- Live suites Day 1/4/7/8 passed; Day 2 passed on rerun earlier today (occasionally flaky).
- Device checks on RMX2170 (debug + release) with TEMPORARY accounts A–E, all **deleted** (sign-in fails with `invalid_credentials` for each):
  - Deliberate recoverable error (invalid invite code on the join tab): user saw the localized message; the app kept working; the event was queued locally with sanitized content — the typed code and the account e-mail were absent — and persisted across restarts/reinstall.
  - Fresh-signup push-token registration (see table).
- **Not verified:** server-side receipt of diagnostic events and the live RLS proof (migration not applied), iOS (everything), home-screen widgets, Reduce Motion/haptics/animation smoothness on device. Emulator was used for offline toggling earlier in the day; the phone's airplane mode was left ON as found.

## 4. Blocked / needs the owner ⏳
**The ADR-ENV-14 migration is not applied to the production project (`ustm`).** `npx supabase db push --remote --dry-run` correctly listed only this migration, but the real push was **blocked by the automation safety classifier** ("Blind Apply") and I did not try to work around it. Consequences until applied:
- `report_client_error` does not exist server-side (confirmed: the live test fails with "Could not find the function"); the app handles this gracefully (events stay queued, capped, retried).
- `day10_diagnostics_live_test.dart` (RLS: report-only, no read/update/delete, no impersonation, validation, rate limit) has **not passed**.

To apply (your decision): `npx supabase db push --remote` from `F:\dev\us`, then run the live test and the verification SQL in `docs/RELEASE_CHECKLIST.md` §2. After both pass and the manual items you care about are checked, the tag can be promoted to `day-10-done`.

## 5. Honest summary
Visual polish, the diagnostics client, release configuration and the release APK are done and verified on a real device; two real defects (missing `INTERNET`, token-before-profile) were caught by the new audit/diagnostics; the production migration and the live RLS proof, iOS and widgets remain open.

## 6. Housekeeping
- Screenshots are in `build/.tmp/shots/` (gitignored). **One of them shows your personal notifications — delete the whole folder.**
- The phone is signed out of Between Us (sign in with your own account); the emulator's stylus-handwriting setting was disabled for typing (emulator only).
