# Day 9 Report — Localization, Offline Recovery & Edge Cases

**Date:** 2026-12-01  
**Status:** ✅ Verified (see final evidence below; open items listed)  
**Scope:** Day 9 only — RTL/LTR, Dark/Light visual audit, offline recovery, stale-state and edge-case QA, static analysis, Day 8 live FCM secret re-check, security audit, debug Android APK/device verification. No release build, iOS verification, or Day 10 release work.

---

## Planned files

- `lib/app.dart`, `lib/providers/theme_mode_provider.dart`, `lib/features/profile/presentation/settings_screen.dart`
- `lib/core/localization/l10n/app_messages_{ar,en}.arb` and generated localization output
- Focused widget/unit/live-test files under `test/`
- `progress/day-09.md`, `progress/STATUS.md`, `progress/HANDOFF.md`

## Starting findings / constraints

- `FIREBASE_SERVICE_ACCOUNT` was re-uploaded by the user as minified single-line JSON. Live verification is still required; no result is assumed.
- `lib/app.dart` currently hard-codes `ThemeMode.dark`; Light theme exists but cannot be selected in the app. Day 9 will expose it through localized Settings UI and cover it with tests.
- The project has no bundled Tajawal/Cairo asset in `pubspec.yaml`. This host will not download or commit an unverified font; actual Arabic font rendering will be checked and reported honestly. **-> Resolved later the same day: Tajawal (OFL 1.1, verified TTF headers) is bundled in `assets/fonts/` and applied for Arabic; visible on device.**
- `RMX2170` is the only known Android device. Its availability/lock state will be checked later; iOS remains unverified on Windows and is outside this day.
- Prior automated device UI attach is known to hang on ColorOS; live Supabase tests plus manual APK installation remain the supported fallback.

## QA approach

- Every Flutter/test/build command will run with `TEMP` and `TMP` set to `F:\dev\us\build\.tmp`.
- Screenshots, if the device is online, will remain in ignored `build/.tmp/`, be visually reviewed, then deleted before the commit.
- The FCM test must distinguish service-account parse/OAuth/FCM HTTP-v1 reachability from actual notification delivery. A deliberately dummy token cannot prove delivery.
- The requested 16 acceptance scenarios will be audited early and marked per scenario as automated/live-Supabase verified, Android-device verified, manual/iOS-required, or blocked. This does not advance Day 10 release/iOS scope.

## Changes landed

- `lib/providers/theme_mode_provider.dart` (new) + `lib/app.dart`: `themeMode` now comes from `themeModeProvider` (default Dark) instead of the hard-coded `ThemeMode.dark`.
- `settings_screen.dart`: new localized **Appearance** row (Dark/Light toggle). New ARB keys in both locales: `settingsAppearance`, `settingsAppearanceSubtitle`, `appearanceDark`, `appearanceLight`. Appearance is now persisted in `shared_preferences` (verified by force-restarting the app on RMX2170: still Light).
- `pairing_screen.dart`, `profile_screen.dart`, `little_notes_section.dart`: render-time error states showed raw `e.toString()`; now show localized `error_sync_failed`.
- `test/widget/day9_appearance_and_layout_test.dart` (new, 6 tests): default theme, Settings/Login/CharacterSelect at 375px + 1.6x text scale in AR/EN × Dark/Light with no exception, directionality (RTL for `ar`, LTR for `en`), Appearance toggle.
- `test/integration/day8_live_supabase_test.dart`: enabled-branch now fails on `firebase_secret_missing` / `firebase_secret_invalid_format` / `error`, and requires sent+failed > 0.
- `test/integration/day2_live_supabase_test.dart`: removed a duplicated `..subscribe(...)` on one channel; the realtime client threw "tried to subscribe multiple times". Test defect, not an app defect; assertions unchanged.

## QA Report — Day 9 (all commands run with `TEMP`/`TMP=F:\dev\us\build\.tmp`)

> The sections up to "16 acceptance scenarios" record the **first pass** in chronological order and are kept for honesty; where they say "unverified/open", the later sections ("final evidence", "Fixes", "Remaining open items") supersede them.

### Tests Run
- `flutter doctor`: no issues found (Flutter 3.47.7, Android SDK 36.1.0).
- `flutter analyze`: **No issues found.**
- `flutter test test/unit test/widget_test.dart test/widget`: **65 passed, 0 failed** (first pass; final run: **188 passed**).
- Live Supabase suites (`--dart-define-from-file=.env`): Day 1 ✓, Day 2 ✓ (after test fix above), Day 4 ✓, Day 7 ✓, Day 8 ✓.
  - Day 4: **failed once** in a batch run (output not captured, cause unknown), then passed on two reruns. Treat as flaky/unexplained.
- `flutter build apk --debug --dart-define-from-file=.env`: built; `adb install -r --user 0` on RMX2170: **Success** (package `com.betweenus.between_us`).

### FCM live check (Day 8 follow-up)
- `push-dispatch` with `notes_enabled=true` returned `{dispatched: false, sent_count: 0, failed_count: 1, cleaned_stale: 0}`.
- No `firebase_secret_missing` / `firebase_secret_invalid_format` / `error`. So the single-line `FIREBASE_SERVICE_ACCOUNT` **parses** and the function reached the FCM HTTP v1 send step (`failed_count: 1` is the deliberately fake token).
- **Superseded:** real delivery to RMX2170 *was* verified in the second session, but only after fixing the token registration (the app was registering the Firebase installation id instead of an FCM registration token). See "Fixes" and scenario 14.

### Device / visual QA
- **First pass:** RMX2170 (`326b22a7`) was locked; no on-device checks were possible.
- **Second pass (phone unlocked by the user):** temporary screenshots in `build/.tmp/shots/` (s1–s7), reviewed. (You deleted that folder afterwards; a new `build/.tmp/shots/` was created later - see Incidents.) Debug APK `com.betweenus.between_us` installed with `--user 0`.
  - **Defect found & fixed — splash hung:** the signed-in account sat on the splash spinner for 3+ minutes (device state: airplane mode ON with Wi-Fi connected but unvalidated, ping ~755 ms). `SplashScreen._routeUser` awaited profile/couple with no timeout. Fix: 8 s timeout, and on any failure a signed-in user now goes to `/home` (cached status + offline banner) instead of hanging or being sent to Login (which can't work offline). Regression tests: `test/widget/day9_splash_offline_test.dart` (2 tests: hang→/home after timeout; throw→/home). After the fix the app reached the Pairing screen within ~14 s. **Caveat:** I can't separate the fix from the network recovering at the same time, and I did not verify the new tests fail on the old code.
  - **Pairing screen (Arabic, Dark), 1.0x font:** RTL correct (tabs right-to-left, sign-out icon on the leading side, invite card fits, no overflow, readable contrast).
  - **Pairing "join" tab at 1.6x system font:** hint `اكتب كود الدعوة (8 حروف)` was **truncated with an ellipsis** (`8 حر…`). Fixed by using a wrapping `hintText` with `hintMaxLines: 2`; re-checked on device, now fully visible on two lines. System font scale was restored to 1.0.
  - **Not verified on device:** English/LTR, Light mode, and every screen after pairing (Home, Sweet Jar, Settings, Profile, Notifications, Interaction Detail, Welcome Envelope). The signed-in account is mid-pairing (waiting for a partner), and I did not pair, create, or alter any account data to reach them. Offline behaviour was only observed incidentally (see splash), not tested by toggling the network. Haptics/animation smoothness not assessed.
  - **Incident:** one `adb input tap` was sent without checking focus and landed in the ColorOS Alarm app, which had launched itself (uid of `com.coloros.alarmclock`, not Between Us) at the same moment. The tap was on the title area, not a toggle; I don't believe any alarm changed, but I can't prove their earlier state (all were shown off). Later taps were gated on Between Us having focus.
  - **Left as found:** the phone's airplane mode is ON (I did not change it).
- **Superseded:** a 76-case matrix (`day10_responsive_screens_test.dart`: 19 screen variants x AR/EN x Dark/Light at 375px/1.6x with long Arabic/emoji text, 48dp targets, direction checks) now covers every screen, and `day10_design_system_test.dart` measures WCAG contrast (text >=4.5:1, controls/status dots >=3:1) over every ambience backdrop.

### Remaining open items (after the verification round)
1. **Android/iOS widgets** were not added to a home screen: widget rendering/refresh/expiry unverified on device; **iOS unverified everywhere** (no iPhone/Mac; Day 10 with Codemagic/SideStore).
2. Not assessed on device: Reduce Motion, background-pause, haptics, animation smoothness, and the Lottie art inside the takeover card (the single captured frame showed an empty art area).
3. Realtime: <1 s latency not measured; simultaneous partner writes only unit-tested; the emulator did not receive B's reply gesture live while foregrounded (recovered on resume), worth re-checking on a second real device. Live Realtime tests (Day 2, Day 4) failed once each and passed on rerun (causes not captured).
4. Invite-code 24 h expiry not time-tested; unpair via UI not exercised this round; rapid duplicate *notes* rate limit not verified on device.
5. String audit is guard-tested for colors/spacing/radii only; user-visible strings were checked by grep + the AR/EN matrix, not by an exhaustive automated rule.
6. `flutter build` prints a Built-in Kotlin plugin warning (build succeeds). Device-level display dimming on RMX2170 after midnight affects screenshots only.
7. **Resolved this round (were open before):** Tajawal font, raw exception text (all 13 sites now use `localizedErrorMessage`), theme persistence, relative-time grammar, real FCM delivery.

### 16 acceptance scenarios — final evidence (RMX2170 real device + Pixel_8_Edited_API_36 emulator, two TEMPORARY accounts)
Legend: **D** = observed on the real devices today · **L** = passed in a live Supabase test today · **U** = unit/widget test. iOS: unverified everywhere (no iPhone/Mac).

| # | Scenario | Evidence | Status |
|---|---|---|---|
| 1 | Registration & profile | D: sign-up + onboarding on both devices; L Day 1. **Bug found & fixed:** tapping the character *image* did not select it (see Fixes) | ✓ Verified |
| 2 | Couple + invite code | D: A created couple with welcome message, got code; L Day 1 (single-use). 24h expiry not time-tested | ✓ (expiry unverified) |
| 3 | Redeem + welcome envelope | D: B redeemed code on phone, envelope showed A's message once; later restarts went straight to Home | ✓ Verified |
| 4 | Third member / RLS | L Day 1 (3rd member rejected, RLS isolation) | ✓ Verified (API level) |
| 5 | Independent dimensions | D: A changed mood only → B kept activity+availability; availability only; activity only | ✓ Verified |
| 6 | Quick preset | D: A tapped "بذاكر 📚" → B received activity/availability | ✓ Verified |
| 7 | Realtime + simultaneous | D: A→B updates arrive within seconds (adb timing, not a <1s measurement); simultaneous writes only unit/last-write-wins | ⚠️ Partial |
| 8 | Lazy expiration | D: "باخد استراحة" (30 min) expired to "مسترخي" on both devices with mood+availability preserved. Android widget not added to the home screen → widget expiry unverified on device | ⚠️ App verified, widget unverified |
| 9 | Fallback chain + sync script | U Day 3 (+ placeholders displayed on device); asset deletion not exercised on device | ✓ Automated |
| 10 | Notes, interactions, reply back | D: note A→B; hug takeover captured on B; "ردّها 🤍" sent (DB + A's UI). A (emulator) did **not** receive B's reply live while foregrounded — appeared after resume. Haptics not measurable | ⚠️ Mostly verified |
| 11 | Sweet Jar | D: B wrote a note (miss_me), A drew it with author + age; edit/delete & no-repeat via L Day 7 / U | ✓ Verified |
| 12 | Animations / takeover / Sync Magic / Reduce Motion | D: takeover card, Sync Magic, Together scene seen; smoothness, Reduce Motion, background pause and the Lottie art inside the takeover (empty in the one frame captured) not assessed | ⚠️ Partial |
| 13 | Widgets (Android/iOS) | Not added to the home screen; payload U only; iOS unverifiable | ❓ Unverified |
| 14 | Prefs + Hide Activity | D: Hide Activity on B → A saw "مسترخي" with mood/availability intact; **real FCM push** received (generic copy, no note text, `vis=PRIVATE`, `between_us_channel`); pref gating via L Day 8 (toggle not exercised on device) | ✓ Verified |
| 15 | Offline recovery + stale >6h | D: emulator network cut → "محفوظ محلياً" banner → **auto-sync 17 s after reconnect** (after fix), B received once; stale label "متحدّث من شوية" seen live. Phone airplane mode untouched | ✓ Verified (after fix) |
| 16 | Unpair + deletion | D: "Delete account" via UI on both devices; sign-in then fails with `invalid_credentials`. Unpair via UI not exercised this round (L) | ✓ Deletion verified |

### Fixes found by this verification round (all covered by tests)
- **FCM never registered a usable token:** `register()/onRegistered` returns the Firebase *installation id*, not an FCM registration token → `push-dispatch` could never reach a device. Now uses `getToken()`; verified with a real push on RMX2170 (generic text, no note content, own channel). Added the `between_us_channel` notification channel (pushes had fallen back to the generic channel).
- **Selecting a character by tapping its picture failed** (`SquishBounceWrapper` swallows taps) → avatar ignores pointers inside the card; labels no longer ellipsized (`تسبيح (بن…`). Regression tests fail without the fix.
- **Offline changes never auto-synced** while the app stayed open → pending status now retries every 15 s until synced.
- **Backgrounded app showed stale notes/gestures/partner data** → refresh on resume (also refreshes a partner's changed avatar).
- Splash could hang for a signed-in user when requests hang → 8 s timeout then Home.
- Arabic relative times ("من 1 ساعات") → ICU plurals; content timestamps (notes, gestures, jar) no longer say "updated a while ago".
- Light theme: status-bar icons were white on a light page → centralized overlay style (verified on device + emulator).
- Layout overflows found by the new 375px/1.6× matrix: Home greeting row; birth-date tile (Display name, Profile).

### Other checks today
- Theme persistence: switched to Light, force-restarted the app on RMX2170 → still Light ✓.
- AR↔EN: emulator Settings in English/LTR/Light verified; phone verified in Arabic/RTL.
- Rate limit: two fast identical gestures → localized "استنى كام ثانية…" ✓. (Rapid duplicate *notes* not verified: my first send did not register.)
- Test totals: `flutter analyze` clean; **188 unit/widget tests** pass; live suites Day 1/4/7/8 pass, Day 2 passed on rerun (failed once, cause not captured — treat live Realtime tests as occasionally flaky; Day 4 also failed once earlier and passed on rerun).

### Device/host observations (not app defects)
- RMX2170 screenshots after midnight show a uniform ~33% darkening of the whole display (measured `#A5A3AE` vs the expected pale lavender); the same Light screen on the emulator is bright and correct → device-level behaviour. Status-bar icons are untouched by it.
- Emulator (Gboard) occasionally drops typed text / shows a stylus tutorial; the emulator also needed one internal reboot. Used a slower typing helper and the phone for text entry.
- A Google "Save password?" prompt appeared on the phone for temp accounts; declined each time.

### Incidents (honest log)
- One blind `adb input tap` landed in the ColorOS Alarm app (it had launched itself); no alarm changed as far as I can tell.
- `dumpsys notification --noredact` once printed other apps' notification text into my session, and a swipe opened the notification shade so one screenshot (`build/.tmp/shots/DELETE_ME_contains_personal_notifications.png`) shows your personal notifications. **Delete `build/.tmp/shots/`** (local, gitignored, never committed). All later notification checks used a filter that prints only this app's records.
- The phone's own Between Us session was signed out to test with temp accounts; sign back in with your account. Font scale was changed to 1.6 for a test and restored to 1.0; airplane mode left ON as found.

### Secrets audit
- `git status --ignored`: `.env`, `android/app/google-services.json`, `android/local.properties`, `build/`, `.dart_tool/` all ignored.
- Tracked files: only `.env.example` matches secret-like names, and its values are placeholders (differ from `.env`). `git grep` for private-key/API-key patterns hit only the `service_role` role name and a `BEGIN PRIVATE KEY` string constant in `push-dispatch/index.ts` (PEM header handling), no key material.
- `.claude/worktrees/` is untracked (stale agent worktrees); **not staged**.

### Honest Summary
Analyze clean, 65 unit/widget tests and 5 live suites pass; FCM secret parses and reaches FCM HTTP v1, but real push delivery, all on-device visual checks, the Arabic font, and the remaining raw-error strings are open.
