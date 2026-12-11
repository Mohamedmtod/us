# Day 13 Progress Report — Brand Identity, Polish, Celebration Wow & Hand-off Release (`day-13-done`)

**Date:** 2026-12-10  
**Tag:** `day-13-done`  
**Build Version:** `1.0.0+2` (`versionCode=2`, `versionName=1.0.0`)  
**Signing Status:** `debug-signed release` (no `android/key.properties` / upload keystore yet — installable directly on test/partner devices, NOT for Play Store upload)  
**Rollback Backup:** `build/.tmp/rollback/app-release-49770f7.apk` (`49770f7`, `71,302,433` bytes)

---

## 1. Delivered

### Phase A — Arabic Brand Identity, Adaptive Icon, Android 12+ Splash & Adaptive Widgets
- **Localized Labels:**
  - `android/app/src/main/AndroidManifest.xml`: `android:label="بينّا"`, `android:roundIcon="@mipmap/ic_launcher_round"`, widget receiver labels `"بينّا (صغير)"` and `"بينّا (متوسط)"` (kept `applicationId = com.betweenus.between_us` and `pubspec.yaml` `name: between_us` frozen).
  - `ios/Runner/Info.plist`: `CFBundleDisplayName` → `"بينّا"` (**`unverified`** — no Mac).
- **App Icons & Previews (`tool/make_app_icon.dart`):**
  - Generated gradient-normalized SDF Starry Twilight moon + nestled lavender/blush hearts artwork across 5×2 Android `mipmap-*/ic_launcher{,_round}.png`, pre-API-31 `drawable/launch_icon.png`, 15 opaque RGB iOS `AppIcon.appiconset/*.png` (`unverified`), and `drawable-nodpi/widget_preview_{medium,small}.png`.
  - Added API 26+ adaptive icon & monochrome layers (`drawable/ic_launcher_background.xml`, `drawable/ic_launcher_foreground.xml` inside safe 66dp center, `mipmap-anydpi-v26/ic_launcher{,_round}.xml`).
- **Android 12+ & Legacy Splash Screens:**
  - Added `res/values-v31/styles.xml` and `res/values-night-v31/styles.xml` (`windowSplashScreenBackground = #082674`, `windowSplashScreenAnimatedIcon = @drawable/ic_launcher_foreground`).
  - Replaced white `launch_background.xml` (default + `drawable-v21/`) with `@drawable/ic_launcher_background` + centered `@drawable/launch_icon`.
- **Adaptive Home Widgets (`BetweenUsSmallWidgetProvider.kt`, `BetweenUsMediumWidgetProvider.kt`, `BetweenUsWidgetHelper.kt`):**
  - Added `onAppWidgetOptionsChanged` + `getAppWidgetOptions(appWidgetId)` sizing (`clamp(56, min(wDp, hDp) * 0.42, 112)` applied on API 31+ via `setViewLayoutWidth`/`Height`), set safe default avatar sizes to **`56dp`** (with Arabic placeholders `"أنا"` / `"شريكك"` / `"بذاكر · عادي"` / `"رايقة · عادي"`) so default `minHeight="110dp"` never clips before resize, moved Small widget `pending_request_badge` above characters, and added live-styled `previewImage`, `description` (`values/strings.xml`), and `initialKeyguardLayout` in `between_us_widget_*_info.xml`.

### Phase B — Enlarged Interaction Moment, Celebration Burst & Real Lottie JSONs
- **Enlarged Moment & Glow (`home_screen.dart`, `interaction_moment.dart`):**
  - Enlarged `CharacterRenderer` inside `InteractionMomentStage` (`92 → 116dp`), drawn gesture scenes (`136 → 176px`), Lottie overlays (`56 → 80px` accept/request, `44 → 56px` reject), added animated `RadialGradient` glow backdrop, `_ConcentricRingPainter` ring wave, `precacheImage` + `gaplessPlayback: true`, and fixed pre-existing `SingleTickerProviderStateMixin` ticker re-creation on `planChanged`.
- **Single-Shot Celebration Burst (`lib/shared/animations/celebration_burst.dart`):**
  - Added 900ms `CustomPainter` particle burst (hearts, sparkles, stars) styled strictly with `context.starry.*` tokens, disabled completely when Reduce Motion is active (`animate == false`), and gated by `playOnceId` so rebuilds never replay.
- **Real Keyframed Lottie Assets (`tool/make_lottie.dart`):**
  - Replaced all 7 tiny placeholders (`assets/lottie/{hearts,hug_takeover,kiss_takeover,cheer_up_takeover,cloud,zzz,steam}.json`) with multi-layer keyframed Bodymovin v5.7.4 compositions (`2,107 – 4,706` bytes each).
- **Tests:**
  - Added `test/widget/day13_celebration_test.dart`, `test/widget/day13_lottie_test.dart`, and extended `test/widget/day11_interaction_moment_test.dart`.

### Phase C — Versioning, Helper & Scoped Verification
- Bumped `pubspec.yaml` and `lib/core/diagnostics/app_diagnostics.dart` (`AppInfo.version`) to `1.0.0+2`.
- Added `tool/capture_round.sh` for repeatable SHA-256 screenshot capture.
- Full verification log committed in `progress/qa-evidence-day13.md`.

---

## 2. Honest Unverified, Manual & Deferred Items

- **`OWNER ACTION REQUIRED` (Unpaired Orphan QA Rows + Service-Role Verification):**
  - An earlier aborted setup run (`~18:20 UTC`) created 2 unpaired `qa.*@gmail.com` users in `auth.users` before `create_couple` succeeded (never paired in `couples`), without saving their credentials locally.
  - Furthermore, while the two tracked QA accounts (`qa.a.1796926911457@gmail.com`, `qa.b.1796926911457@gmail.com`) returned `HTTP 400 invalid_credentials` after `/profile` deletion (proving `auth.users` deletion), anon REST reads under RLS always return 0 rows and are **not** proof of cascade cleanup across `profiles`, `couples`, `interactions`, `sweet_jar_notes`, `device_tokens`.
  - **Owner SQL cleanup/check in Supabase Studio:** run `SELECT id, email, created_at FROM auth.users WHERE email LIKE 'qa.%@gmail.com';` and purge any `qa.*@gmail.com` rows + confirm 0 rows in `profiles`/`couples`/`device_tokens`.
- **`unverified` — `RMX2170` Android 12 Splash Center Icon:** `a_splash_cold.png` via `am start` verified the `#082674` background only (center splash icon on `RMX2170` is **`unverified`**; full Android 12+ splash icon was verified on `Pixel_8` emulator in `a_emu_splash.png`).
- **`MANUAL CHECK REQUIRED` (Launcher Widget Default + Resize on `RMX2170`):** Clean-uninstalling the APK on `RMX2170` cleared the pinned home-screen widget. Default XML avatar size was tightened to `56dp` so default `minHeight="110dp"` avoids clipping before resize, and `onAppWidgetOptionsChanged` scales up to `112dp` on resize — both default drop-in and manual resize require manual check on `RMX2170`.
- **`unverified` — iOS:** `CFBundleDisplayName` (`بينّا`) and all 15 `AppIcon.appiconset` opaque PNGs + `BetweenUsWidget.swift` cannot be compiled or tested without a Mac/iPhone.
- **`not measured` — Frame Timing (`60fps`):** `adb shell dumpsys gfxinfo com.betweenus.between_us` reported `Total frames rendered: 0` (Flutter renders to `SurfaceView`/Impeller outside Android's `ViewRootImpl` tracker). Real frame timing requires a `flutter run --profile` + DevTools Timeline session.
- **Deferred — Shake Gesture (Accelerometer):** Deferred cleanly to `progress/HANDOFF.md` (requires gravity-filtering / `TYPE_LINEAR_ACCELERATION` + `EventChannel` + lifecycle stream teardown in `onPause`/`dispose`; risk outweighs benefit vs existing tap/hold-to-send gestures).
- **Deferred (Owner Action / Separate Scope):** Re-enable **Confirm email** in Supabase Auth; supply release keystore (`android/key.properties`) before any Play Store distribution; Phase 2 outfit recolor (`ADR-ENV-19`, paused for Gate 0 skin-bleed proof); personalized waist-up art generation.
