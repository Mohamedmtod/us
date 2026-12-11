# STATUS.md — Current Project Status

**Last Updated:** Day 13 done (`day-13-done`, 2026-12-10)

---

## Current Day
- **Day:** Day 13 (Arabic Brand Identity `بينّا`, Adaptive Icon, Android 12+ Splash, Adaptive Widget, Enlarged Moments + `CelebrationBurst` + 7 Real Lottie JSONs, `1.0.0+2` `debug-signed release`) complete
- **Status:** ✅ `day-13-done`: Rollback APK preserved (`build/.tmp/rollback/app-release-49770f7.apk`), Arabic labels & SDF twilight icon verified on `Pixel_8` (`a_emu_drawer.png`, `a_emu_splash.png`; `RMX2170` splash background `#082674` verified while center icon on `RMX2170` is `unverified`), adaptive widgets (`56dp` safe default with Arabic placeholders, scaling up to `112dp` on resize), enlarged `176px`/`116dp` moment + `CelebrationBurst` + 7 keyframed Lottie JSONs tested & live-verified, `/sweet_jar`, `/settings`, `/notifications` persistence, `/profile`, `betweenus://home` verified live (`progress/qa-evidence-day13.md`), `flutter analyze` clean (0 issues), **247/247** unit/widget tests pass, Release APK `1.0.0+2` (`resources.arsc` 22/22 core + icon/preview assets), tracked QA accounts returned `HTTP 400 invalid_credentials` after `/profile` delete (`service_role` cascade table count `unverified` + 2 earlier unpaired `qa.*` orphan accounts flagged for owner cleanup).
- **Remaining for Owner / Deferred:** (1) **`OWNER ACTION REQUIRED`**: Purge any leftover `qa.%@gmail.com` rows in Supabase Auth (`auth.users`) & verify 0 downstream rows, then re-enable **Confirm email**; (2) **`MANUAL CHECK REQUIRED`**: Re-pin `بينّا` widget on `RMX2170` (check default `56dp` + drag resize) and check Android 12 splash icon on `RMX2170` (`unverified`); (3) iOS build/WidgetKit/AppIcon verification on Mac (`unverified`); (4) Release keystore before Play Store (currently `debug-signed release`); (5) Deferred: Shake gesture (gravity filtering + `EventChannel` lifecycle), Phase 2 Gate 0 skin-bleed proof (`ADR-ENV-19`), optional waist-up personalized art.
- **Active Agent:** Main Orchestrator (Day 13 closed cleanly; ready to deliver to Tasbeeh or polish remaining deferred items if desired)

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
| Day 10 | ✅ Done | qa-agent + all | Diagnostics live in production (RLS proven), design system + contrast/responsive tests, release APK + checklist + `codemagic.yaml`; fixes: missing `INTERNET` in release, FCM token before profile (`day-10-done`) |
| Day 11 | ✅ Done | Orchestrator | ADR-ENV-15 & ADR-ENV-16, migration `20261208000100` live, Request/Accept/Reject banners, `InteractionMomentStage`, `gestures/` sync pipeline, `ART_PROMPTS.md` v1 system + **26/26 art synced**, `pending_request` widget indicator, 235 tests + 8/8 live E2E (`day-11-ready`) |
| Day 12 | ✅ Done | Orchestrator | Transparent 22 core scenes + frameless `RadialGradient` halo + `72dp` widget & lavender pill, `ADR-ENV-17` (`36/36` fallback, static 22/22 `R.drawable.*` widget map verified in `resources.arsc`, top Request Banner + `ensureVisible`, Reduce Motion lock fix), `ADR-ENV-18` (208 AR/EN keys, 34 `_girl` twins, `kReviewedNeutralArbKeys` guard + Girl-UI tests), 241 tests pass (`day-12-done`) |
| Day 13 | ✅ Done | Orchestrator | Arabic name `بينّا`, SDF twilight icon (legacy+adaptive+monochrome+iOS unverified), Android 12+ `values-v31` splash (`Pixel_8` full, `RMX2170` icon unverified), adaptive widget (`56dp` safe default + Arabic placeholders, resize up to `112dp`), enlarged `176px`/`116dp` moment + `CelebrationBurst` + 7 real Lottie JSONs, `1.0.0+2` `debug-signed release`, 247/247 tests pass, committed `qa-evidence-day13.md` (`day-13-done`) |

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

## Next Steps (finish stage)
1. Final character art + animations; run `dart run tool/sync_character_assets.dart`; re-check the 375px/1.6x matrix and take fresh device screenshots
2. iOS: run `codemagic.yaml` (pin a valid Xcode version), add the WidgetKit target, wire `betweenus://`, sideload and verify on iPhone
3. Add Android home-screen widgets to RMX2170 and verify refresh/expiry
4. **Last:** re-enable Confirm email in Supabase Auth; rebuild the release APK and take the final screenshots
