# STATUS.md — Current Project Status

**Last Updated:** Day 2 Complete

---

## Current Day
- **Day:** Day 2 Complete → Ready for Day 3
- **Status:** 🟢 Day 2 Landed (18 unit/widget tests + 3 live Supabase E2E tests + APK + `RMX2170` install/launch pass)
- **Active Agent:** Main Orchestrator (handing off to Day 3 `native-widgets-agent`)

---

## Checkpoint Progress

| Day | Status | Agent | Notes |
|---|---|---|---|
| Pre-Day | ✅ Done | Orchestrator | Environment structure, docs, `.env`, GitHub remote, character sheets |
| Day 1 | ✅ Done | backend-agent + flutter-agent + qa-agent | Flutter scaffold, 3 migrations pushed, Auth/Profile/Pairing, live 2-account E2E verified (`day-01-done`) |
| Day 2 | ✅ Done | backend-agent + flutter-agent + qa-agent | ADR-ENV-07 DB redaction migration pushed, 3D Status, 4 Quick Presets, Realtime, Lazy Expiration, Offline sync, `RMX2170` APK launch verified |
| Day 3 | ⏳ Next | native-widgets-agent | Character Renderer, Unified Asset Sync (`tool/sync_character_assets.dart`, `manifest.json`) |
| Day 4 | ⏳ Pending | flutter-agent | Communication, First-Open Envelope |
| Day 5 | ⏳ Pending | native-widgets-agent | iOS/Android Widgets |
| Day 6 | ⏳ Pending | flutter-agent | Animations, Ambience |
| Day 7 | ⏳ Pending | flutter-agent | Sweet Jar, Sync Magic |
| Day 8 | ⏳ Pending | flutter-agent | Notifications, Privacy |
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

## Next Steps (Day 3 — `native-widgets-agent`)
1. Complete `CharacterRenderer` 3-tier fallback (`exact -> activity_normal -> base`) + `manifest.json`
2. Build `tool/sync_character_assets.dart` exporting `512x512` (Flutter) and `256x256` (iOS Widget + Android Drawables)
3. Populate clean placeholder PNGs cleanly across all 3 targets so real art drops in with zero code changes

---

**Status:** 🟢 Ready for Day 3 (`native-widgets-agent`)
