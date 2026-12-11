# HANDOFF.md — Agent Communication

**Last Updated:** Day 13 done (`day-13-done`, 2026-12-10)

---

## From Day 13 → Owner / Next Session

### Landed (`day-13-done`, details: `progress/day-13.md` & `progress/qa-evidence-day13.md`)
- **Identity & Launch Polish:** App renamed to **`بينّا`** (`AndroidManifest.xml`, widget labels `بينّا (صغير)` / `(متوسط)`, iOS `CFBundleDisplayName` unverified). Generated Starry Twilight crescent + dual-heart SDF icons via `tool/make_app_icon.dart` (5×2 legacy/round Android PNGs, `ic_launcher_{background,foreground}.xml` + `mipmap-anydpi-v26/`, pre-API-31 `launch_icon.png`, widget picker previews, 15 opaque RGB iOS icons unverified) and Android 12+ splash (`values-v31/styles.xml`, `values-night-v31/styles.xml`, `#082674` backdrop).
- **Adaptive Home Widgets:** Added `onAppWidgetOptionsChanged` + `getAppWidgetOptions(id)` responsive avatar sizing (`56–112dp` on API 31+), tightened default avatar size to `56dp` with Arabic XML placeholders (`أنا` / `شريكك` / `بذاكر · عادي` / `رايقة · عادي`) so default `minHeight="110dp"` never clips before resize, moved Small `pending_request_badge` above characters, and added live-styled picker previews/description/keyguard layout.
- **Interaction Wow & Real Lottie JSONs:** Enlarged `InteractionMomentStage` (`116dp` avatars / `176px` drawn scenes / `80px` Lottie), added `RadialGradient` glow backdrop, expanding `_ConcentricRingPainter`, `precacheImage` + `gaplessPlayback`, single-shot `CelebrationBurst` (`lib/shared/animations/celebration_burst.dart`, strictly Reduce Motion safe & `playOnceId`-gated), fixed `planChanged` controller reuse bug, and generated all 7 real keyframed Lottie JSONs via `tool/make_lottie.dart`.
- **Release Bump & Evidence:** Bumped `pubspec.yaml` + `AppInfo.version` to `1.0.0+2` (`debug-signed release`), preserved `49770f7` rollback APK in `build/.tmp/rollback/app-release-49770f7.apk`, verified 247/247 tests + `resources.arsc` (`22/22` core + brand resources) + live device Round 1–3 evidence in `progress/qa-evidence-day13.md`.

### **`OWNER ACTION REQUIRED`** — Supabase QA Cleanup & Confirm Email
1. **Clean up 2 unpaired orphan QA accounts + verify cascade deletion (`service_role` SQL):**
   - An earlier aborted setup run (`2026-12-10 ~18:20 UTC`) created 2 unpaired `qa.*@gmail.com` accounts in `auth.users` before `create_couple` ran (never paired in `couples`) without saving credentials. Also, anon REST under RLS always returns 0 rows, so downstream deletion (`profiles`, `couples`, `interactions`, `sweet_jar_notes`, `device_tokens`) for the two tracked deleted accounts (`f10ef7f3-95e2-4465-9873-ded6ef62e927`, `d1379117-f5c5-4916-8e32-d7c8c2c3e3b1`) is **`unverified` without `service_role` SQL**.
   - Run in Supabase Studio SQL Editor: `SELECT id, email, created_at FROM auth.users WHERE email LIKE 'qa.%@gmail.com';` and delete any leftover `qa.*@gmail.com` test rows, then verify 0 rows remain in `profiles`, `couples`, `device_tokens`.
2. **Confirm Email (Last Pre-Launch Step):** Re-enable **Confirm email** in Supabase Auth dashboard before distributing to Tasbeeh.

### Other Deferred / Manual Items
3. **Finger-Drag Widget Resize (`RMX2170` — `MANUAL CHECK REQUIRED`):** Launcher icon (`بينّا`), Android 12+ splash center icon, Widget Picker previews (`بينّا (صغير)` / `(متوسط)`), and pinned default `4×2` widget (`56dp` non-clipping layout) are now verified live on `RMX2170`. Only dragging the resize border by finger on `RMX2170` (`onAppWidgetOptionsChanged` scaling up to `112dp`) remains for manual check (synthetic ADB swipe did not trigger Realme Launcher resize drag).
4. **iOS Build & Widget (`unverified`):** Run `codemagic.yaml` on Mac, add WidgetKit extension target, verify `بينّا` display name & `AppIcon.appiconset`, sideload & test on iPhone.
5. **Deferred Feature — Shake Gesture (Accelerometer):** Explicitly deferred from Day 13: reliable shake detection requires gravity isolation (`TYPE_LINEAR_ACCELERATION` / high-pass filtering, since raw `12 m/s²` overlaps static `9.8 m/s²` gravity) plus continuous `EventChannel` + lifecycle teardown (`onPause`/`dispose`), carrying high risk/battery overhead relative to existing tap/hold-to-send UX.
6. **Release Keystore (Optional / Play Store Only):** Current Release APK is **`debug-signed release`** (no `android/key.properties`). Sideloading works directly, but Play Store or future keystore-signed upgrades require generating a persistent upload keystore outside Git.
7. **Optional Future Visual Upgrades:** Phase 2 In-App Outfit Color Switcher (`ADR-ENV-19`, paused for Gate 0 skin-bleed proof) and personalized Waist-Up character scenes (perfume shop / coding / university / cozy home).
