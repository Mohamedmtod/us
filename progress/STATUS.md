# STATUS.md — Current Project Status

**Last Updated:** Day 10 ready (`day-10-ready`); production diagnostics migration pending owner approval

---

## Current Day
- **Day:** Day 10 — ready, not done
- **Status:** 🟡 `day-10-ready`: design system, diagnostics client, release APK and release docs done; 210 tests + analyze clean; **blocked item:** the ADR-ENV-14 migration is NOT applied to production (push was blocked by the automation safety classifier) so the live RLS proof and server-side logging are unverified; iOS and widgets unverified
- **Active Agent:** Main Orchestrator (waiting on owner for the migration push)

---

## Checkpoint Progress

| Day | Status | Agent | Notes |
|---|---|---|---|
| Pre-Day | ✅ Done | Orchestrator | Environment structure, docs, `.env`, GitHub remote, character sheets |
| Day 1 | ✅ Done | backend-agent + flutter-agent + qa-agent | Flutter scaffold, 3 migrations pushed, Auth/Profile/Pairing, live 2-account E2E verified (`day-01-done`) |
| Day 2 | ✅ Done | backend-agent + flutter-agent + qa-agent | ADR-ENV-07 DB redaction migration pushed, 3D Status, 4 Quick Presets, Realtime, Lazy Expiration, Offline sync, `RMX2170` APK launch verified |
| Day 3 | ✅ Done | native-widgets-agent + flutter-agent + qa-agent | `manifest.json` (22 scenes), `tool/sync_character_assets.dart`, 512x512 Flutter + 256x256 iOS/Android sync, `CharacterRenderer` 3-tier fallback + Together Mode, 27 tests + APK pass (`day-03-done`) |
| Day 4 | ✅ Done | backend-agent + flutter-agent + qa-agent | Welcome Envelope (`member_two` guard), Little Notes (200 chars, quick picks, Realtime), 6 Interactions + Reply Back, 10s rate limits, 33 tests + live E2E + APK pass (`day-04-done`) |
| Day 5 | ✅ Done | native-widgets-agent + flutter-agent + qa-agent | `home_widget` 15-key sync, Android Small/Medium AppWidgets + `AlarmManager` expiry + `betweenus://home` deep link, iOS WidgetKit source (unverified on Windows), 36 tests + APK + `RMX2170` install (`day-05-done`) |
| Day 6 | ✅ Done | flutter-agent + qa-agent | `flutter_animate`, `lottie` (7 JSONs + fallback), breathing `RepaintBoundary`, squish+heart+haptic, hold-to-send ripple, 2s takeover + `viewed_at`, `reduce_motion` + lifecycle pause, Day/Night ambience + stars, 43 tests + APK + `RMX2170` (`day-06-done`) |
| Day 7 | ✅ Done | flutter-agent + qa-agent | Sweet Jar (`/sweet_jar` CRUD, 5 categories, 200 chars, non-repeating draw, Realtime), Sync Magic `#2C7B91 → #9681D9`, Together Mode toggle + fallback, 52 tests + live Sweet Jar E2E + APK + `RMX2170` (`day-07-done`) |
| Day 8 | ✅ Done | backend-agent + flutter-agent + qa-agent | `push-dispatch` deployed, `/notifications` selective toggles, `hide_activity` Settings toggle, `firebase_messaging` Android token sync, Realtime In-App banners, 59 tests + live Day 8 E2E + APK + `RMX2170` (`day-08-done`) |
| Day 9 | ✅ Verified | flutter-agent + qa-agent | Persisted theme, Tajawal, localized errors, FCM token fix + channel, resume refresh, offline auto-retry, character-select tap fix, Arabic plurals; evidence for all 16 scenarios on RMX2170 + Pixel 8 emulator (`day-09-verified`) |
| Day 10 | 🟡 Ready (`day-10-ready`) | qa-agent + all | `StarryTokens` design system + contrast/responsive tests, `AppDiagnostics` (+ ADR-ENV-14 migration written, **not applied**), release APK built and smoke-tested on RMX2170, `codemagic.yaml`, `RELEASE_CHECKLIST.md`; fixes: missing `INTERNET` in release, FCM token before profile |

---

## Resolved Blockers
- [x] Supabase project created & live connection verified
- [x] Live 2-account pairing, 3rd-member rejection, and RLS isolation verified (`day1_live_supabase_test.dart`)
- [x] Live Realtime sync, partial updates, and ADR-ENV-07 `hide_activity` DB redaction verified (`day2_live_supabase_test.dart`)
- [x] Real Android device (`RMX2170`, Android 12): Day 2 APK installed & `am start` succeeded (interactive 2-phone UI tapping not performed)

## Remaining / Deferred Items (Honest)
- Android/iOS home-screen widgets unverified on device; iOS unverified everywhere (no iPhone/Mac)
- Reduce Motion, haptics, background pause, animation smoothness and Lottie art in the takeover not assessed on device
- Live Realtime Supabase tests (Day 2, Day 4) occasionally flaky (pass on rerun)
- Re-enable **Confirm email** in Supabase Auth before production release
- Scene PNGs (22 character/together scenes) still placeholders; real art arrives Day 10
- Apple ID + Codemagic + iOS device testing (Day 10)
- `build/.tmp/shots/` contains one screenshot with your personal notifications: delete the folder (gitignored, never committed)

---

## Next Steps
1. **Owner:** apply the diagnostics migration: `npx supabase db push --remote` (preview with `--dry-run`), then run `flutter test test/integration/day10_diagnostics_live_test.dart --dart-define-from-file=.env` and the SQL in `docs/RELEASE_CHECKLIST.md` §2; if green, promote the tag to `day-10-done`
2. Re-enable **Confirm email** in Supabase Auth before real users sign up
3. Run the `codemagic.yaml` workflow (pin a valid Xcode version), sideload the unsigned IPA, and verify iOS on an iPhone
4. Delete `build/.tmp/shots/` (contains one screenshot with personal notifications)
