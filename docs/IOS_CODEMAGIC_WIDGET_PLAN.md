# Between Us — iOS Codemagic → GitHub Releases & WidgetKit V2 Plan

> **Status:** Code & pipeline prepared on Windows (`2026-12-21`). **iOS app & WidgetKit V2 remain `unverified`** until built on Codemagic macOS and tested on Mohamed's physical iPhone via SideStore.

---

## 1. Architecture Overview

```
git tag ios-v1.0.0+2 && git push origin ios-v1.0.0+2
            │
            ▼
  Codemagic Free Tier (mac_mini_m2, 500 min/month, no credit card)
            │
            ├─ Build 1: BetweenUs-unsigned.ipa             (main app only, 1 App ID — guaranteed fallback)
            ├─ Build 2: BetweenUs-with-widget-unsigned.ipa (main app + WidgetKit V2, 2 App IDs — best-effort)
            │
            ▼
  GitHub Rolling Release (`ios-latest` — replaced in-place every build)
            │
            ├─ https://github.com/Mohamedmtod/us/releases/download/ios-latest/BetweenUs-with-widget-unsigned.ipa
            └─ https://github.com/Mohamedmtod/us/releases/download/ios-latest/BetweenUs-unsigned.ipa
            │
            ▼
  iOS Shortcut → SideStore on Mohamed's iPhone (free Apple ID, 7-day refresh)
```

- **Why single rolling release (`ios-latest`)?** Every build deletes the previous `.ipa` assets from `ios-latest` and uploads the fresh ones in-place (never creates duplicate releases). That way your iOS Shortcut always uses the exact same permanent filename and URL.
- **Why `ios-v*` tag-only triggers?** Normal `git push` to `main` and updates to the rolling `ios-latest` release tag do **not** consume Codemagic free minutes. Only pushing a tag matching `ios-v*` (or pressing *Start new build* in Codemagic) runs the macOS build.
- **Why two IPAs?** Free Apple IDs have a **3-App-ID/week** limit in SideStore. Build 1 always ships cleanly with 1 App ID. Build 2 injects the `BetweenUsWidgetExtension` target via [tool/add_ios_widget_target.rb](../tool/add_ios_widget_target.rb) without touching `project.pbxproj` in git, and is non-blocking so a widget Xcode issue never stops Build 1 from publishing.
- **No Cloudflare impact:** This pipeline never touches `deploy/update-release.ps1`, Cloudflare Pages, or R2.

---

## 2. One-Time User Setup (~3 minutes)

1. **Create a GitHub Fine-Grained PAT (`GH_RELEASE_TOKEN`):**
   - GitHub → Settings → Developer settings → Fine-grained tokens → Generate new token.
   - Repository access: **Only select repositories** → `Mohamedmtod/us`.
   - Permissions: **Contents → Read and write**.
   - Copy the token.
2. **Connect Codemagic to GitHub:**
   - Sign in at `https://codemagic.io` with GitHub (free tier, no credit card).
   - Add application → select `Mohamedmtod/us` → choose **Flutter App (via `codemagic.yaml`)**.
3. **Create Environment Variable Group `between_us_env`:**
   - In Codemagic App Settings → Environment variables → Group name: **`between_us_env`**
   - Add these 3 variables (mark all **Secure**):
     - `SUPABASE_URL` (from local `.env`)
     - `SUPABASE_ANON_KEY` (from local `.env`)
     - `GH_RELEASE_TOKEN` (the PAT from Step 1)
4. **Optional (so future agents can monitor builds via API):**
   - Tell the agent to check Codemagic build logs or paste any Xcode error if a build fails.

---

## 3. How to Trigger a New iOS Release (For Any Future Agent)

1. Ensure `main` is green (`flutter analyze` + tests pass) and pushed to `origin/main`.
2. Create and push an `ios-v*` tag matching `pubspec.yaml`:
   ```powershell
   git tag ios-v1.0.0+2
   git push origin ios-v1.0.0+2
   ```
3. Wait ~10–15 minutes for Codemagic workflow `ios-unsigned-ipa-release`.
4. Your iOS Shortcut downloads straight from the fixed `ios-latest` release URL (or open `https://github.com/Mohamedmtod/us/releases/tag/ios-latest`) → open in **SideStore** → sign & install.

---

## 4. What Was Prepared for iOS

| File | Purpose |
|---|---|
| [ios/Runner/Info.plist](../ios/Runner/Info.plist) | Added `CFBundleURLTypes` scheme `betweenus` for `betweenus://login-callback` (Confirm Email & Password Recovery) and `betweenus://home`. |
| [ios/BetweenUsWidget/BetweenUsWidget.swift](../ios/BetweenUsWidget/BetweenUsWidget.swift) | Upgraded to **WidgetKit V2**: reads all 64 frozen payload keys (ADR-ENV-16/19/20/23/28), 11-theme `WidgetPalette` with Modern Twilight fallback, priority layout (Active Moment → Pending Request → Fresh Note Bubble → Idle), gender-correct Arabic labels, RTL, `iOS 17+` `containerBackground` with `iOS 15–16` fallback, star dots on dark themes only. |
| [ios/BetweenUsWidget/Assets.xcassets](../ios/BetweenUsWidget/Assets.xcassets) | Verified all 32 synced character/gesture `.imageset`s are present. |
| [tool/add_ios_widget_target.rb](../tool/add_ios_widget_target.rb) | Idempotent Ruby (`xcodeproj`) script run on macOS/Codemagic to add and embed `BetweenUsWidgetExtension` (`com.betweenus.betweenUs.BetweenUsWidget`). |
| [codemagic.yaml](../codemagic.yaml) | Tag-triggered (`ios-v*`) workflow building both IPAs and replacing the single rolling `ios-latest` GitHub Release in-place. |

---

## 5. Troubleshooting Table (First Mac Build)

| Symptom | Fix |
|---|---|
| `Xcode 16.4 not available` | Change `xcode:` in `codemagic.yaml` to a version listed in Codemagic's current image list (pin it, do not use `latest`). |
| CocoaPods / iOS deployment target error | Check `ios/Podfile` platform line matches `15.0`. |
| `BetweenUsWidget.swift` compile error | Build 1 (`BetweenUs-unsigned.ipa`) still ships! Fix the reported Swift line and push a new `ios-v*` tag (e.g. `ios-v1.0.0+2-r2`). |
| SideStore `App ID limit` or widget doesn't load data | Free Apple IDs limit App IDs (3/week) and may strip/modify App Group IDs during re-sign. Install `BetweenUs-unsigned.ipa` (1 App ID) to use the full main app immediately. |
| `GH_RELEASE_TOKEN` upload fails | Verify the fine-grained PAT has **Contents: Read & write** on `Mohamedmtod/us` and is not expired. IPAs are always saved in Codemagic Artifacts too. |

---

## 6. Device Verification Checklist (Tick After Testing on iPhone)

- [ ] `BetweenUs-unsigned.ipa` builds cleanly on Codemagic
- [ ] `BetweenUs-with-widget-unsigned.ipa` builds cleanly on Codemagic
- [ ] Both IPAs appear in GitHub Releases
- [ ] App installs & launches on Mohamed's iPhone via SideStore
- [ ] Login / Realtime sync works with Tasbeeh's Android phone
- [ ] Deep link `betweenus://login-callback` opens the app
- [ ] WidgetKit V2 Small & Medium appear & reflect theme/status/note/pending/moment
- [ ] SideStore 7-day refresh confirmed
