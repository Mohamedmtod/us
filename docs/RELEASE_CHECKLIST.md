# RELEASE_CHECKLIST.md — Between Us

Honest status legend: ✅ verified · ⚠️ partially verified · ❓ unverified · ⏳ needs the owner

Last reviewed: 2026-12-20 (zero-Docker simplified QA setup). Environment lock (ADR-ENV-04): Flutter 3.47.7, Dart 3.13.5, Android SDK 36.

---

## 1. Simplified Release Gates (Zero Docker, Zero Secrets)

| Gate | Command / Pipeline | Status (2026-12-20) |
|---|---|---|
| Static analysis | `flutter analyze --no-pub` | ✅ PASS (`No issues found!`, `4.8s`) |
| Bucket 1 — Unit Core, SQL/Edge & Design Guards | `tool\run_qa_gates.ps1` | ✅ **178/178** pass (`14.9s`) |
| Bucket 2 — Unit Domain & Tool | `tool\run_qa_gates.ps1` | ✅ **46/46** pass (`7.7s`) |
| Bucket 3 — Widget Core | `tool\run_qa_gates.ps1` | ✅ **120/120** pass (`14.2s`) |
| Bucket 4 — Widget Screens & QA | `tool\run_qa_gates.ps1` | ✅ **38/38** pass (`9.6s`) |
| **Total fast automated suite** | `tool\run_qa_gates.ps1` | ✅ **387 passed · 0 failed · 0 blocked** (`46.8s`) |
| Production migrations parity | `npx supabase migration list --remote` | ✅ **9/9** synced on `ustm` (`fpebzeokqccvtftqxzrq`) |
| Release APK (local) | `flutter build apk --release --dart-define-from-file=.env` | ✅ **74.1 MB**, `1.0.0+2`, **Widget V2 (`ADR-ENV-28`)**, `--tree-shake-icons` (`Phosphor.ttf` 15.5 KB), **debug-signed** (no `android/key.properties`) |
| Free CI workflow | `.github/workflows/qa_gates.yml` | ✅ Zero-Docker, zero-secret GitHub Actions |

## 2. Current App Baseline (2026-12-20)

- **Version:** `1.0.0+2` (`com.betweenus.between_us`)
- **Widget V2 (`ADR-ENV-28`):** Theme-aware Android home-screen widget reading all **11 themes** from Dart's single-source `WidgetThemePalette`; dedicated `/widget_settings` screen with live Small/Medium design preview, `followAppTheme` switch, 5 toggles, and one-tap `requestPinAppWidget` button; **4-frame hug/kiss `ViewFlipper` animation**; accept/decline interactive request buttons; synced 256×256 feathered `drawable-nodpi` art; visually verified on `emulator-5554` (22 matrix shots + real pinned launcher widget).
- **Themes (`ADR-ENV-26` & `ADR-ENV-27`):** **11 curated poetic themes** (6 Night with stars + 5 Daylight without stars), grouped into Night/Daylight sections in Settings, single-source `themePresetProvider`, short `<= 10`-char `diagnosticsCode` wire codes.
- **Icons:** Unified `AppIcons` registry backed by `phosphoricons_flutter: ^1.1.1` (Regular + Fill only, zero Duotone, explicit RTL `matchTextDirection`), dedicated `AppIcons.sweetJar` (`jarLabel`), `AppIcons.widget`, and `AppIcons.pin`.
- **Navbar:** `64px` frosted `StarryAppBar` aligned at `16px` with body cards.
- **Art & Recolor:** 32 transparent scenes + 90 Gate-0 verified masks.
- **Latest emulator captures:** `UIUX_2026-12-20/` (`09`–`70` + `widget_v2/`, gitignored).

## 3. Device / OS Verification Matrix

| Platform / Device | OS | APK / Build | Status |
|---|---|---|---|
| `emulator-5554` (`Pixel_8`) | Android | `1.0.0+2` (`74.1 MB`) | ✅ Home, Sweet Jar, 11 themes, grouped picker, `64px` navbar, `jarLabel` icon, `/widget_settings`, real `Add to home screen` pin dialog & live pinned widget visually verified |
| `RMX2170` (physical Android) | Android 12 | `1.0.0+2` | ⏳ Owner checking today (widget pin/resize/rotation, killed-app FCM push) |
| iPhone (sideloaded IPA) | iOS 15+ | `BetweenUs-unsigned.ipa` | ❓ Unverified / deferred (no Mac/iPhone; WidgetKit target & `betweenus://` URL scheme pending) |

## 4. Exact Remaining Pre-Ship Items (Owner Checklist)

1. ⏳ **Physical Android check (`RMX2170`)** on `1.0.0+2` APK: widget pin/resize/rotation + killed-app FCM push delivery.
2. ⏳ **Re-enable Supabase Confirm email** (Auth settings) after both real accounts are created/confirmed.
3. ⏳ **Delete leftover test notes in Sweet Jar** (`SSSSS` and `SS` from Mohamed) so Tasbeeh starts with a clean jar.
4. ⚠️ **APK Signing / `versionCode` check:** `android/key.properties` is not present locally, so `app-release.apk` is **debug-signed** (`1.0.0+2`). If a previously distributed APK was signed with a separate Release Keystore, use that original keystore and bump `versionCode` to `+3` before publishing an in-place upgrade.

## 5. Secret / Artifact Audit (Before Every Commit)

Never commit: `.env`, `android/app/google-services.json`, `android/key.properties`, `*.jks`/`*.keystore`, `*.p8`, `service-account*.json`, `secrets/`, `art-source/`, `build/`, `UIUX_*/`.
Always stage files explicitly by path when untracked workspace directories (e.g. `.wrangler/`, `deploy/`) exist.
