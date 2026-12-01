# HANDOFF.md — Agent Communication

**Last Updated:** Day 9 Complete (with open items)

---

## From Day 9 → Day 10 (`qa-agent` + all agents)

### Landed on Day 9
✓ Day 8 FCM re-check: single-line `FIREBASE_SERVICE_ACCOUNT` now parses and `push-dispatch` reaches FCM HTTP v1 (response `failed_count: 1` for the fake test token; no secret_missing/invalid_format).  
✓ Real-app Dark/Light selection: `themeModeProvider` + localized Appearance row in Settings (previously forced Dark).  
✓ Render-time raw `e.toString()` errors replaced by localized `error_sync_failed` (pairing, profile, little notes).  
✓ `flutter analyze` clean; 65 unit/widget tests pass; live Day 1/2/4/7/8 suites pass; debug APK built and installed on `RMX2170`.  
✓ Secrets audit clean (details in `progress/day-09.md`).

### Open items carried into Day 10 (honest)
- ⚠️ **Real FCM delivery to a device is unverified** — needs a real token from a signed-in, paired RMX2170 session.
- ⚠️ **No on-device visual QA was done**: RMX2170 was locked; no screenshots, no navigation, no offline toggle on device. Unlock the phone and walk Splash → Auth → Onboarding → Pairing → Envelope → Home → Sweet Jar → Profile → Settings → Notifications in AR/EN, Dark/Light.
- ⚠️ **Arabic font (Tajawal/Cairo) not bundled** — CONTRACTS §13 deviation; needs an approved font asset.
- ⚠️ 10 `catch`-block error states still show raw exception text (login, signup, pairing ×2, character_select, notifications, interactions, little_notes, sweet_jar dialog).
- Appearance choice is not persisted across restarts.
- Layout tests cover Settings/Login/CharacterSelect/Home only; Pairing, Envelope, Sweet Jar, Profile, Notifications, Splash, Interaction Detail, display-name not layout-tested.
- 16-scenario audit: none fully device-verified; see per-scenario table in `progress/day-09.md`. Scenario 13 (widgets) is unverified; iOS unverified everywhere.
- Day 4 live suite failed once in a batch run (cause not captured) and passed on two reruns — possibly flaky (10s rate limits / Realtime timing).
- Day 2 live test had a duplicate `subscribe` (fixed in the test file).

### Day 10 scope reminder
Final assets, full 16-scenario execution on real devices, release builds, iOS (Codemagic/SideStore), install docs, final QA report. Re-enable **Confirm email** in Supabase Auth before release.

**Hand off to: Day 10 `qa-agent` + all agents**
