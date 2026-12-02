# HANDOFF.md — Agent Communication

**Last Updated:** Day 10 ready (`day-10-ready`)

---

## From Day 10 → Owner / release

### Landed (details: `progress/day-10.md`, `docs/RELEASE_CHECKLIST.md`)
- Design system (`StarryTokens`), 8/12/16/24 scale, measured contrast tests, 76-case responsive matrix.
- Central diagnostics: ADR-ENV-14 + CONTRACTS entry, migration `20261202000100_adr_env_14_app_error_logs.sql`, `AppDiagnostics` client (sanitized, queued, never blocks), unit tests, live RLS test.
- Release: INTERNET permission fix, app label, signing via optional `android/key.properties`, release APK (61.4 MB) smoke-tested on RMX2170, `codemagic.yaml` (never run), iOS static review, checklist with the diagnostics SQL.
- Fixes: FCM token registered only after the profile exists; operation-name sanitizing; flush/TTL races.

### Needs you
- **Apply the migration to production** (blocked for automation): `npx supabase db push --remote`. Then run the live diagnostics test and the SQL checks in the checklist. Until then diagnostics stay in the local queue.
- Re-enable **Confirm email** in Supabase Auth.
- iOS and home-screen widgets remain unverified (no iPhone/Mac; widget extension is not an Xcode target).
- Delete `build/.tmp/shots/` (one image shows your personal notifications). Sign back into the app on RMX2170; airplane mode was left ON as found.
