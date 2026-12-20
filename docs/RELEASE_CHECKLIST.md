# RELEASE_CHECKLIST.md — Between Us

Honest status legend: ✅ verified · ⚠️ partially verified · ⛔ blocked · ❓ unverified · ⏳ needs the owner

Last reviewed: Day 21 QA Elevation (2026-12-20). Environment lock (ADR-ENV-04): Flutter 3.47.7, Dart 3.13.5, Android SDK 36.

---

## 1. Strict Release Gates

No APK may be declared **final release ready** unless all automated gates pass, physical Android checks are complete, and zero P0/P1 issues remain open.

| Gate | Command / Pipeline | Status (2026-12-20) |
|---|---|---|
| Static analysis | `flutter analyze --no-pub` | ✅ PASS (`No issues found!`, 5.0s) |
| Bucket 1 — Unit Core & Guards | `tool\run_qa_gates.ps1` | ✅ **170/170** pass (10.6s) |
| Bucket 2 — Unit Domain & Tool | `tool\run_qa_gates.ps1` | ✅ **46/46** pass (7.3s) |
| Bucket 3 — Widget Core | `tool\run_qa_gates.ps1` | ✅ **120/120** pass (17.4s) |
| Bucket 4 — Widget Screens & QA | `tool\run_qa_gates.ps1` | ✅ **38/38** pass (32.2s) |
| **Total fast automated suite** | `tool\run_qa_gates.ps1` | ✅ **374 passed · 0 failed** |
| Local Supabase integration | `tool\run_qa_gates.ps1 -IncludeLocalSupabase` / CI `.github/workflows/qa_gates.yml` | ⛔ BLOCKED locally (Docker Desktop daemon not running); wired in free CI |
| Edge Function static test | `deno test supabase/functions/push-dispatch/index_test.ts` | ❓ Not run locally (no Deno verification in this turn) |
| Opt-in prod smoke test | `flutter test test/integration/qa_production_smoke_test.dart --dart-define-from-file=.env --dart-define=RUN_PROD_SMOKE=true` | ⏭️ Skipped by default (11 opt-in live/smoke tests total) |
| Release APK | `flutter build apk --release --dart-define-from-file=.env` | ✅ **74.0 MB**, `--tree-shake-icons` (`Phosphor.ttf` 14.9 KB), launched on `emulator-5554` |
| Secret / artifact audit | `git status --ignored`, explicit path staging | ✅ zero secrets committed |

## 2. Current App Baseline (2026-12-20)

- **Version:** `1.0.0+2` (`com.betweenus.between_us`)
- **Themes (`ADR-ENV-26` & `ADR-ENV-27`):** **11 curated poetic themes** (6 Night with stars + 5 Daylight without stars), grouped into Night/Daylight sections in Settings, single-source `themePresetProvider`, short `<= 10`-char `diagnosticsCode` wire codes.
- **Icons:** Unified `AppIcons` registry backed by `phosphoricons_flutter: ^1.1.1` (Regular + Fill only, zero Duotone, explicit RTL `matchTextDirection`), dedicated `AppIcons.sweetJar` (`jarLabel`) icon.
- **Navbar:** `64px` frosted `StarryAppBar` aligned at `16px` with body cards.
- **Art & Recolor:** 32 transparent scenes + 90 Gate-0 verified masks.
- **Latest emulator captures:** `UIUX_2026-12-20/` (`09`–`70`, gitignored).

## 3. Supabase (project `ustm`, ref `fpebzeokqccvtftqxzrq`)

1. **Apply pending migrations** (ADR-ENV-09: migrations only, never dashboard SQL):
   ```
   npx supabase migration list --remote
   npx supabase db push --remote --dry-run
   npx supabase db push --remote
   ```
2. **Local / CI verification script:** `supabase/tests/qa_schema_rls_verify.sql` verifies RLS enabled on all 9 public tables, 0 policies on `app_error_logs`, 5 required RPCs, 4 interaction lifecycle columns, and all 11 theme diagnostics codes (`<= 10` chars).
3. **Auth → Confirm email:** ⏳ **Re-enable as the last step before final release.**
4. **Edge Function secret:** `FIREBASE_SERVICE_ACCOUNT` (single-line JSON). Real push previously verified on `RMX2170` (2026-12-02); needs re-check on final `1.0.0+2` release APK.

## 4. Device / OS Verification Matrix

| Platform / Device | OS | APK / Build | Status |
|---|---|---|---|
| `emulator-5554` (`Pixel_8`) | Android | `1.0.0+2` (`74.0 MB`) | ✅ Home, Sweet Jar, 11 themes, grouped picker, `64px` navbar & `jarLabel` icon visually verified |
| `RMX2170` (physical Android) | Android 12 | `1.0.0+2` | ❓ Unverified today (widget resize, killed-app FCM, rotation, live pair cycle need physical run) |
| iPhone (sideloaded IPA) | iOS 15+ | `BetweenUs-unsigned.ipa` | ❓ Unverified (no Mac/iPhone; WidgetKit target & `betweenus://` URL scheme still missing in Xcode) |

## 5. Known Limitations / Open Items Before Final Public Sign-Off

1. Run `tool\run_qa_gates.ps1 -IncludeLocalSupabase` (after starting Docker Desktop) or let `.github/workflows/qa_gates.yml` run on GitHub Actions to verify migrations + `qa_schema_rls_verify.sql` end-to-end.
2. Physical Android (`RMX2170`) final smoke check on `1.0.0+2` APK: home-screen widget pin/resize/rotation, killed-app push delivery, deep link open, and Reduce Motion / haptics feel.
3. Re-enable Supabase **Confirm email** as the final step before handing off publicly.
4. Keep **iOS** clearly marked pending until a Mac/iPhone is available to add the WidgetKit target, App Group, and `betweenus://` scheme in Xcode.

## 6. Secret / Artifact Audit (Before Every Commit)

Never commit: `.env`, `android/app/google-services.json`, `android/key.properties`, `*.jks`/`*.keystore`, `*.p8`, `service-account*.json`, `secrets/`, `art-source/`, `build/`, `UIUX_*/`.
Always stage files explicitly by path when untracked workspace directories (e.g. `.wrangler/`, `deploy/`) exist.
