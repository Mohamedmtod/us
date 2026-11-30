# STATUS.md — Current Project Status

**Last Updated:** Day 7 Complete

---

## Current Day
- **Day:** Day 7 Complete → Ready for Day 8
- **Status:** 🟢 Day 7 Landed (Sweet Jar `/sweet_jar` CRUD + non-repeating draw + Realtime, Sync Magic `#2C7B91 → #9681D9`, Together Mode Settings toggle + side-by-side fallback, 52 unit/widget tests + live 2-account Sweet Jar E2E + APK + `RMX2170` install pass)
- **Active Agent:** Main Orchestrator (handing off to Day 8 `backend-agent` / `flutter-agent`)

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
| Day 8 | ⏳ Next | backend-agent + flutter-agent | Notifications, Privacy (Firebase FCM/APNs, Edge Functions, Privacy toggles) |
| Day 9 | ⏳ Pending | qa-agent | RTL/LTR Audit, Offline Testing |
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

## Next Steps (Day 8 — `backend-agent` & `flutter-agent`)
1. Obtain Firebase configuration & Service Account JSON (for zero-cost FCM push)
2. Implement Notification Preferences screen (`/notifications`), device token registration, and Supabase Edge Function push delivery
3. Implement `hide_activity` & privacy controls in Settings / Privacy UI matching ADR-ENV-07

---

**Status:** 🟢 Ready for Day 5 (`native-widgets-agent`)
