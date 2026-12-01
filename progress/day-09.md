# Day 9 Report — Localization, Offline Recovery & Edge Cases

**Date:** 2026-12-01  
**Status:** 🟡 Landed with open items (see "Known gaps" and "Honest Summary")  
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
- The project has no bundled Tajawal/Cairo asset in `pubspec.yaml`. This host will not download or commit an unverified font; actual Arabic font rendering will be checked and reported honestly.
- `RMX2170` is the only known Android device. Its availability/lock state will be checked later; iOS remains unverified on Windows and is outside this day.
- Prior automated device UI attach is known to hang on ColorOS; live Supabase tests plus manual APK installation remain the supported fallback.

## QA approach

- Every Flutter/test/build command will run with `TEMP` and `TMP` set to `F:\dev\us\build\.tmp`.
- Screenshots, if the device is online, will remain in ignored `build/.tmp/`, be visually reviewed, then deleted before the commit.
- The FCM test must distinguish service-account parse/OAuth/FCM HTTP-v1 reachability from actual notification delivery. A deliberately dummy token cannot prove delivery.
- The requested 16 acceptance scenarios will be audited early and marked per scenario as automated/live-Supabase verified, Android-device verified, manual/iOS-required, or blocked. This does not advance Day 10 release/iOS scope.

## Changes landed

- `lib/providers/theme_mode_provider.dart` (new) + `lib/app.dart`: `themeMode` now comes from `themeModeProvider` (default Dark) instead of the hard-coded `ThemeMode.dark`.
- `settings_screen.dart`: new localized **Appearance** row (Dark/Light toggle). New ARB keys in both locales: `settingsAppearance`, `settingsAppearanceSubtitle`, `appearanceDark`, `appearanceLight`. Appearance is **not persisted** across app restarts (session-only; resets to Dark).
- `pairing_screen.dart`, `profile_screen.dart`, `little_notes_section.dart`: render-time error states showed raw `e.toString()`; now show localized `error_sync_failed`.
- `test/widget/day9_appearance_and_layout_test.dart` (new, 6 tests): default theme, Settings/Login/CharacterSelect at 375px + 1.6x text scale in AR/EN × Dark/Light with no exception, directionality (RTL for `ar`, LTR for `en`), Appearance toggle.
- `test/integration/day8_live_supabase_test.dart`: enabled-branch now fails on `firebase_secret_missing` / `firebase_secret_invalid_format` / `error`, and requires sent+failed > 0.
- `test/integration/day2_live_supabase_test.dart`: removed a duplicated `..subscribe(...)` on one channel; the realtime client threw "tried to subscribe multiple times". Test defect, not an app defect; assertions unchanged.

## QA Report — Day 9 (all commands run with `TEMP`/`TMP=F:\dev\us\build\.tmp`)

### Tests Run
- `flutter doctor`: no issues found (Flutter 3.47.7, Android SDK 36.1.0).
- `flutter analyze`: **No issues found.**
- `flutter test test/unit test/widget_test.dart test/widget`: **65 passed, 0 failed.**
- Live Supabase suites (`--dart-define-from-file=.env`): Day 1 ✓, Day 2 ✓ (after test fix above), Day 4 ✓, Day 7 ✓, Day 8 ✓.
  - Day 4: **failed once** in a batch run (output not captured, cause unknown), then passed on two reruns. Treat as flaky/unexplained.
- `flutter build apk --debug --dart-define-from-file=.env`: built; `adb install -r --user 0` on RMX2170: **Success** (package `com.betweenus.between_us`).

### FCM live check (Day 8 follow-up)
- `push-dispatch` with `notes_enabled=true` returned `{dispatched: false, sent_count: 0, failed_count: 1, cleaned_stale: 0}`.
- No `firebase_secret_missing` / `firebase_secret_invalid_format` / `error`. So the single-line `FIREBASE_SERVICE_ACCOUNT` **parses** and the function reached the FCM HTTP v1 send step (`failed_count: 1` is the deliberately fake token).
- ⚠️ **Real notification delivery to RMX2170 is still UNVERIFIED.** That needs a real FCM token from a signed-in, paired device session. I did not obtain one. I did not read `device_tokens` or the secret. I also did not inspect the exact FCM/OAuth error for the dummy token.

### Device / visual QA
- **First pass:** RMX2170 (`326b22a7`) was locked; no on-device checks were possible.
- **Second pass (phone unlocked by the user):** temporary screenshots in `build/.tmp/shots/` (s1–s7), reviewed. **They have NOT been deleted** — the delete command was denied, so they remain locally in the gitignored `build/` folder (not committed). One of them (s3) shows a live single-use invite code. Delete the folder manually. Debug APK `com.betweenus.between_us` installed with `--user 0`.
  - **Defect found & fixed — splash hung:** the signed-in account sat on the splash spinner for 3+ minutes (device state: airplane mode ON with Wi-Fi connected but unvalidated, ping ~755 ms). `SplashScreen._routeUser` awaited profile/couple with no timeout. Fix: 8 s timeout, and on any failure a signed-in user now goes to `/home` (cached status + offline banner) instead of hanging or being sent to Login (which can't work offline). Regression tests: `test/widget/day9_splash_offline_test.dart` (2 tests: hang→/home after timeout; throw→/home). After the fix the app reached the Pairing screen within ~14 s. **Caveat:** I can't separate the fix from the network recovering at the same time, and I did not verify the new tests fail on the old code.
  - **Pairing screen (Arabic, Dark), 1.0x font:** RTL correct (tabs right-to-left, sign-out icon on the leading side, invite card fits, no overflow, readable contrast).
  - **Pairing "join" tab at 1.6x system font:** hint `اكتب كود الدعوة (8 حروف)` was **truncated with an ellipsis** (`8 حر…`). Fixed by using a wrapping `hintText` with `hintMaxLines: 2`; re-checked on device, now fully visible on two lines. System font scale was restored to 1.0.
  - **Not verified on device:** English/LTR, Light mode, and every screen after pairing (Home, Sweet Jar, Settings, Profile, Notifications, Interaction Detail, Welcome Envelope). The signed-in account is mid-pairing (waiting for a partner), and I did not pair, create, or alter any account data to reach them. Offline behaviour was only observed incidentally (see splash), not tested by toggling the network. Haptics/animation smoothness not assessed.
  - **Incident:** one `adb input tap` was sent without checking focus and landed in the ColorOS Alarm app, which had launched itself (uid of `com.coloros.alarmclock`, not Between Us) at the same moment. The tap was on the title area, not a toggle; I don't believe any alarm changed, but I can't prove their earlier state (all were shown off). Later taps were gated on Between Us having focus.
  - **Left as found:** the phone's airplane mode is ON (I did not change it).
- Layout coverage is from widget tests only (375px, 1.6x text, AR/EN, Dark/Light) for Settings, Login, CharacterSelect, plus the existing Home 375px Light test. Not covered by a layout test this round: Pairing, Welcome Envelope, Sweet Jar, Profile, Notifications, Splash, Interaction Detail, Onboarding display-name. I did not run the full Splash → … → Notifications navigation chain.
- Contrast: only reviewed by reading `colors.dart`/theme tokens; no measured contrast check.

### Known gaps / open findings (not fixed)
1. **Arabic font:** `CONTRACTS.md` §13 requires Tajawal/Cairo. No font is bundled in `pubspec.yaml`, and I did not download one. Arabic renders with the platform default font. **Contract deviation remains open.**
2. **Raw exception text still shown** in 10 `catch`-block error states (login, signup, pairing ×2, character_select, notifications, interactions, little_notes, sweet_jar dialog; plus `e.message` from repositories). Needs a localized-error mapping; deferred.
3. Appearance choice is not persisted across restarts.
4. Hard-coded strings review was a grep of `Text(`/`hintText`/`tooltip` call sites, not an exhaustive audit. Intentional literals: language endonyms (`العربية`/`English`) and `'...'` name placeholder in Home.
5. `flutter build` prints a warning that some plugins don't support Built-in Kotlin yet (build still succeeds).

### 16 acceptance scenarios (early audit; mapped to existing suites, none newly asserted except as noted)
Legend: **L** = passed in live Supabase test today · **U** = passed in unit/widget test today · **D** = on-device verified (none today, device locked) · iOS unverified for all.

| # | Scenario | Evidence today | Status |
|---|---|---|---|
| 1 | Registration & profile | Day 1 live (L) | Verified via live API; not via device UI |
| 2 | Couple + invite code | Day 1 live (L); single-use proven by 3rd-member rejection; 24h expiry not time-tested | Partial |
| 3 | Redeem + welcome envelope | Day 1/4 live (welcome-seen guard) (L); envelope UI (U) | Partial; envelope playback not seen on device |
| 4 | 3rd member / RLS | Day 1 live (L) | Verified via live API |
| 5 | Independent dimensions | Day 2 live (L) + unit (U) | Verified |
| 6 | Quick preset | Unit (U); not asserted live; partner Realtime receipt of a preset not asserted | Partial |
| 7 | Realtime + simultaneous | Day 2 live Realtime (L); <1s latency not measured; simultaneous writes not live-tested | Partial |
| 8 | Lazy expiration (app + widget) | Unit (U); widget expiry is Android source only, not run on device | Partial |
| 9 | Fallback chain + sync script | Day 3 unit/tool tests (U) | Verified (automated) |
| 10 | Notes + interactions + reply back | Day 4 live (L) + widget (U); haptics not on device | Partial |
| 11 | Sweet Jar | Day 7 live (L) + widget (U) | Verified (automated) |
| 12 | Animations / takeover / Reduce Motion | Widget/unit (U); smoothness & haptics not on device | Partial |
| 13 | Widgets | Payload unit tests (U); Android widget not viewed on device; iOS not buildable on Windows | **Unverified** |
| 14 | Prefs + Hide Activity | Day 8 live (L): gating + DB redaction; FCM delivery not proven | Partial |
| 15 | Offline + stale >6h | Unit: offline mutation caches and flushes, stale thresholds (U); no airplane-mode run on device | Partial |
| 16 | Unpair + deletion | `unpair_couple` and `delete_user_account` run in every live test's cleanup; post-deletion RLS block not explicitly asserted | Partial |

### Secrets audit
- `git status --ignored`: `.env`, `android/app/google-services.json`, `android/local.properties`, `build/`, `.dart_tool/` all ignored.
- Tracked files: only `.env.example` matches secret-like names, and its values are placeholders (differ from `.env`). `git grep` for private-key/API-key patterns hit only the `service_role` role name and a `BEGIN PRIVATE KEY` string constant in `push-dispatch/index.ts` (PEM header handling), no key material.
- `.claude/worktrees/` is untracked (stale agent worktrees); **not staged**.

### Honest Summary
Analyze clean, 65 unit/widget tests and 5 live suites pass; FCM secret parses and reaches FCM HTTP v1, but real push delivery, all on-device visual checks, the Arabic font, and the remaining raw-error strings are open.
