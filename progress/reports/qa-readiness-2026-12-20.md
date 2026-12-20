# QA Readiness Report — 2026-12-20 (Zero-Docker)

## Summary

Docker and Deno dependencies were completely removed per owner decision (simple 2-person private app). Replaced with a fast zero-Docker static guard test (`test/unit/qa_migrations_static_guard_test.dart`) covering all 9 Supabase SQL migrations, RLS policies, 5 required RPCs (`create_couple`, `redeem_invite_code`, `unpair_couple`, `delete_user_account`, `report_client_error`), 11 theme diagnostics codes, and `push-dispatch` Edge Function privacy/CORS invariants.

Also caught and fixed two real issues while verifying:
- Corrected RPC names (`join_couple_by_code` → `redeem_invite_code`, `delete_my_account` → `delete_user_account`) in both `qa_migrations_static_guard_test.dart` and `qa_production_smoke_test.dart`.
- Fixed PowerShell 5.1 array counting bug in `tool/run_qa_gates.ps1` (`@(...).Count` instead of `(...).Count`).

---

## Gate Results (Measured — Zero Docker, Zero Blocked)

| Gate | Pass | Fail | Skip | Duration | Status |
|---|---:|---:|---:|---:|---|
| Static Analysis (`flutter analyze --no-pub`) | — | 0 | — | `4.8s` | ✅ PASS (`No issues found!`) |
| Bucket 1 — Unit Core, SQL/Edge & Design Guards | **178** | 0 | 0 | `14.9s` | ✅ PASS |
| Bucket 2 — Unit Domain & Tool | **46** | 0 | 0 | `7.7s` | ✅ PASS |
| Bucket 3 — Widget Core | **120** | 0 | 0 | `14.2s` | ✅ PASS |
| Bucket 4 — Widget Screens & QA | **38** | 0 | 0 | `9.6s` | ✅ PASS |
| **Total Fast Automated Suite** | **382** | **0** | **0** | **`51.2s`** | ✅ **PASS** |
| Production Migrations (`npx supabase migration list --remote`) | **9/9** | 0 | 0 | — | ✅ Synced on `ustm` |
| Opt-in Live / Prod Smoke Tests | 0 | 0 | 11 | — | ⏭️ Skipped by default (require `.env` / `RUN_PROD_SMOKE=true`) |

---

## Remaining Pre-Ship Items for Owner

1. Physical Android (`RMX2170`) check on `1.0.0+2` APK (widget pin/resize/rotation, killed-app FCM push).
2. Re-enable Supabase **Confirm email** after both real accounts are created/confirmed.
3. Delete leftover Sweet Jar test rows (`SSSSS` and `SS`).
4. Signing check: `android/key.properties` is absent locally (APK is debug-signed `1.0.0+2`); if upgrading over a release-keystore build, supply the original keystore and bump `+2` → `+3`.
5. **iOS:** remains explicitly unverified / deferred until a Mac/iPhone is available.
