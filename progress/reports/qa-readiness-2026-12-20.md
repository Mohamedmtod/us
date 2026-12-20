# QA Readiness Report — 2026-12-20

## Summary

Executed the pre-release QA elevation plan (`tool/run_qa_gates.ps1 -IncludeLocalSupabase`) without modifying any production Dart code (`lib/**`) or frozen Supabase migrations (`supabase/migrations/**`).

**Verdict:**
- **Internal Emulator QA:** **GO** (374/374 fast automated tests pass, `flutter analyze` clean, `app-release.apk` `74.0 MB` built & visually inspected on `emulator-5554`).
- **Final Public Release Gate:** **NO-GO (pending 3 items):**
  1. Local / CI Supabase migration + `qa_schema_rls_verify.sql` execution (Docker Desktop daemon not running locally).
  2. Physical Android (`RMX2170`) smoke check on final `1.0.0+2` APK (widget pin/resize/rotation, killed-app FCM push, live deep link).
  3. Re-enable Supabase Auth **Confirm email** before final distribution.
- **iOS:** Explicitly **unverified / pending** (no Mac/iPhone; WidgetKit extension target & `betweenus://` URL scheme still absent in Xcode project).

---

## Gate Results (Measured)

| Gate | Pass | Fail | Skip | Duration | Status |
|---|---:|---:|---:|---:|---|
| Static Analysis (`flutter analyze --no-pub`) | — | 0 | — | 5.0s | ✅ PASS (`No issues found!`) |
| Bucket 1 — Unit Core & Guards | 170 | 0 | 0 | 10.6s | ✅ PASS |
| Bucket 2 — Unit Domain & Tool | 46 | 0 | 0 | 7.3s | ✅ PASS |
| Bucket 3 — Widget Core | 120 | 0 | 0 | 17.4s | ✅ PASS |
| Bucket 4 — Widget Screens & QA | 38 | 0 | 0 | 32.2s | ✅ PASS |
| **Total Fast Automated Suite** | **374** | **0** | **0** | **67.5s** | ✅ **PASS** |
| Gate 5 — Local Supabase Integration | — | — | — | 0s | ⛔ BLOCKED (Docker Desktop daemon not running) |
| Opt-in Live / Prod Smoke Tests | 0 | 0 | 11 | — | ⏭️ Skipped by design (see below) |

### Explicit Reasons for Skipped Tests (11)
- 10 existing `test/integration/day*_live_*.dart` tests: require `--dart-define-from-file=.env` (and `PROBE_*` creds for `day9_live_probe_test.dart`).
- 1 new `test/integration/qa_production_smoke_test.dart`: opt-in production smoke check requiring `--dart-define-from-file=.env --dart-define=RUN_PROD_SMOKE=true` (uses `QaCleanupRegistry` LIFO teardown).

---

## New QA Artifacts Added

- [qa_fixtures.dart](file:///f:/dev/us/test/helpers/qa_fixtures.dart): `FakeClock`, deterministic builders, `expectNoRawBackendLeak`, `expectSanitized`, and `QaCleanupRegistry`.
- [qa_boundaries_and_privacy_test.dart](file:///f:/dev/us/test/unit/qa_boundaries_and_privacy_test.dart): 0/1/200/201 text boundaries, all 8 activity expirations, independent mood/availability preservation, `DiagnosticsSanitizer` redaction & allowlist, `localizedErrorMessage` leak guard, `QaCleanupRegistry` LIFO teardown.
- [qa_routing_and_all_themes_test.dart](file:///f:/dev/us/test/widget/qa_routing_and_all_themes_test.dart): 15-route `routerProvider` verification + `HomeScreen` under **all 11 themes** at `375px / 1.6x` Arabic RTL with zero overflow.
- [qa_widget_edge_cases_test.dart](file:///f:/dev/us/test/unit/qa_widget_edge_cases_test.dart): missing profile/status fallback, expired activity fallback, pending request priority, `AndroidManifest.xml` guards (`INTERNET`, `allowBackup=false`, `betweenus://`), and `BetweenUsWidgetHelper.kt` static `R.drawable` / interactive-state guards.
- [config.toml](file:///f:/dev/us/supabase/config.toml), [qa_schema_rls_verify.sql](file:///f:/dev/us/supabase/tests/qa_schema_rls_verify.sql), [index_test.ts](file:///f:/dev/us/supabase/functions/push-dispatch/index_test.ts), and [qa_production_smoke_test.dart](file:///f:/dev/us/test/integration/qa_production_smoke_test.dart).
- [run_qa_gates.ps1](file:///f:/dev/us/tool/run_qa_gates.ps1) (PowerShell 5.1 split diagnostic runner) and [qa_gates.yml](file:///f:/dev/us/.github/workflows/qa_gates.yml) (free GitHub Actions CI, zero secrets).
- Updated [RELEASE_CHECKLIST.md](file:///f:/dev/us/docs/RELEASE_CHECKLIST.md).

---

## Device / OS / APK Matrix

| Device | OS | Build | Result |
|---|---|---|---|
| `emulator-5554` (`Pixel_8`) | Android | `1.0.0+2` (`74.0 MB`) | ✅ Verified (Home, Sweet Jar, 11 themes, grouped picker, `64px` navbar, `jarLabel` icon) |
| `RMX2170` | Android 12 | `1.0.0+2` | ❓ Unverified in this run |
| iPhone | iOS 15+ | Unsigned IPA | ❓ Unverified (no Mac/iPhone; WidgetKit target & deep link pending) |

---

## Optional Handoff Note for `flutter-agent`
- No production code changes were required to reach 374/374 passing tests. If deeper offline-queue / Realtime-reconnect unit testing without `supabase_flutter` is desired later, consider injecting an abstract `RealtimeClient` wrapper into `StatusRepository`.
