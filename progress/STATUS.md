# STATUS.md — Current Project Status

**Last Updated:** Day 9 Complete (with open items)

---

## Current Day
- **Day:** Day 9 Complete → Ready for Day 10
- **Status:** 🟡 Day 9 Landed with open items (see `progress/day-09.md`): analyze clean, 65 unit/widget tests, live Day 1/2/4/7/8 pass, FCM secret parses & reaches FCM v1 (real push delivery UNVERIFIED), APK installed on `RMX2170` but device was locked so NO on-device visual QA, Arabic font not bundled
- **Active Agent:** Main Orchestrator (handing off to Day 10 `qa-agent`)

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
| Day 9 | ✅ Done (open items) | flutter-agent + qa-agent | Dark/Light Appearance toggle, localized render-time errors, 6 new layout/appearance tests (65 pass), analyze clean, live Day 1/2/4/7/8 pass, FCM secret parses & reaches FCM v1 (real delivery unverified), APK installed on `RMX2170` (device locked, no on-device visual QA), secrets audit clean (`day-09-done`) |
| Day 10 | ⏳ Pending | qa-agent | Final QA, Assets, Release |

---

## Resolved Blockers
- [x] Supabase project created & live connection verified
- [x] Live 2-account pairing, 3rd-member rejection, and RLS isolation verified (`day1_live_supabase_test.dart`)
- [x] Live Realtime sync, partial updates, and ADR-ENV-07 `hide_activity` DB redaction verified (`day2_live_supabase_test.dart`)
- [x] Real Android device (`RMX2170`, Android 12): Day 2 APK installed & `am start` succeeded (interactive 2-phone UI tapping not performed)

## Remaining / Deferred Items (Honest)
- Automated `integration_test` ADB VM-service attach hangs on `RMX2170` (ColorOS); live Supabase tests run via `flutter test` + manual APK install via `adb` (`pidof` returned empty right after `am start`, likely lock screen)
- `C:` drive has `0.37 GB` free (`flutter test` requires `TEMP`/`TMP` redirected to `F:`, and `Pixel_8_Edited_API_36` emulator cannot boot until `C:` has free space)
- Remember to re-enable **Confirm email** in Supabase Auth before production release
- Welcome envelope default message not specified yet (needed by Day 4; can use warm default)
- Scene PNGs (22 individual character/together scenes from `docs/art/ART_PROMPTS.md`) not generated yet (Day 3 uses placeholders + `manifest.json` sync pipeline)
- Firebase Service Account JSON (Day 8)
- Apple ID + Codemagic setup + iOS device testing (Day 10)

---

## Next Steps (Day 10 — `qa-agent` + all agents)
1. Unlock `RMX2170`; do the on-device AR/EN × Dark/Light walkthrough, offline toggle, and real FCM delivery test (needs a real token from a paired session)
2. Bundle an approved Tajawal/Cairo font (CONTRACTS §13) and localize the 10 remaining raw-error `catch` states
3. Execute the 16 scenarios on real devices, final assets, release builds, iOS (Codemagic/SideStore), docs, final QA report

---

**Status:** 🟡 Ready for Day 10 (`qa-agent`)
