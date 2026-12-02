# HANDOFF.md — Agent Communication

**Last Updated:** Day 9 Verified; Day 10 in progress

---

## From Day 9 → Day 10

### Landed and verified on RMX2170 + Pixel_8 emulator (details: `progress/day-09.md`)
- Real FCM push delivered to the phone (generic copy, no note text, `vis=PRIVATE`, `between_us_channel`). Root cause of earlier failures: the app registered the Firebase *installation id* (`register()/onRegistered`) instead of an FCM registration token; now uses `getToken()`.
- Persisted Dark/Light theme, bundled Tajawal, localized gentle errors (no raw exceptions), Arabic plural times, content-age wording.
- Resume refresh (notes/gestures/partner data), offline auto-retry (17 s after reconnect), splash timeout.
- Fixed: tapping a character picture did not select it; labels no longer ellipsized.
- Design system (Day 10 work already landed): `StarryTokens`, 8/12/16/24 spacing, 16px radii, status-bar icon contrast, measured WCAG contrast tests, 76-case responsive matrix (375px, 1.6x, AR/EN, Dark/Light).

### Open items
- Widgets (Android/iOS) and everything iOS unverified; Reduce Motion / haptics / animation smoothness not assessed on device.
- Live Realtime tests occasionally flaky; emulator missed one live Realtime event (recovered on resume).
- Temporary QA accounts used today were deleted; phone is signed out (sign in with your own account). Airplane mode left ON as found.
- `build/.tmp/shots/` holds one screenshot with personal notifications: delete the folder.

## Day 10 scope (in progress)
Central diagnostics (ADR-ENV-14: `app_error_logs`, `report_client_error`, 30-day retention, `AppDiagnostics` with offline queue), release readiness (release APK, `codemagic.yaml`, `RELEASE_CHECKLIST.md`), final QA with fresh temporary accounts, final secret audit.
