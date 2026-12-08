# HANDOFF.md — Agent Communication

**Last Updated:** Day 10 complete (`day-10-done`, 2026-12-08)

---

## From Day 10 → Owner / release

### Landed (details: `progress/day-10.md`, `docs/RELEASE_CHECKLIST.md`)
- Design system (`StarryTokens`), 8/12/16/24 scale, measured contrast tests, 76-case responsive matrix.
- Central diagnostics: ADR-ENV-14 + CONTRACTS entry, migration `20261202000100_adr_env_14_app_error_logs.sql`, `AppDiagnostics` client (sanitized, queued, never blocks), unit tests, live RLS test.
- Release: INTERNET permission fix, app label, signing via optional `android/key.properties`, release APK (61.4 MB) smoke-tested on RMX2170, `codemagic.yaml` (never run), iOS static review, checklist with the diagnostics SQL.
- Fixes: FCM token registered only after the profile exists; operation-name sanitizing; flush/TTL races.

### Resolved (owner, 2026-12-08)
- Migration `20261202000100_adr_env_14_app_error_logs.sql` **applied to production**; verified with `migration list --remote`.
- Live diagnostics RLS test passes against production (2/2); verification SQL in the checklist ran successfully.
- `build/.tmp/shots/` deleted.

### Finish stage (next, owner's plan)
1. Final character art + animations → `dart run tool/sync_character_assets.dart` → re-run analyze/tests and take fresh screenshots.
2. iOS: run `codemagic.yaml` (pin a valid Xcode version), add the WidgetKit extension target, wire the `betweenus://` scheme, sideload with SideStore and verify on an iPhone.
3. Add the Android home-screen widgets on RMX2170 and verify refresh/expiry.
4. **Last step:** re-enable Confirm email in Supabase Auth, rebuild the release APK.
5. Sign back into the app on RMX2170 (it was left signed out); airplane mode is still ON as found.
