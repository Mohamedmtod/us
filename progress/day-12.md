# Day 12 Progress Report — Phase 1 UX/Fallback/Widget Fixes, Transparent Art Polish & Egyptian Copy (`ADR-ENV-17`)

**Date:** 2026-12-10  
**Tag:** `day-12-done`

---

## 1. Delivered

- **Transparent Core Art & Frameless Renderer (`4cb66b0`):**
  - Applied border flood-fill transparency (no trim, preserving `512×512` proportions) to all 22 core scenes via `tool/make_transparent.dart` and synced all 26 scenes atomically (`assets/characters/rendered/`, Android `drawable-nodpi/`, iOS `Assets.xcassets/`, `manifest.json`).
  - Removed `ClipOval` from `_CharacterFrame` and `TogetherCharacterRenderer` (`lib/features/characters/presentation/character_renderer.dart`) and replaced circular `BoxShadow` with soft `RadialGradient` halos using `StarryTokens` only.
  - Polished Android Small (`64dp`) and Medium (`72dp`) widget layouts with separated lavender `pending_request_badge` pill (`android/app/src/main/res/drawable/between_us_pending_pill.xml`).
- **Phase 1 Bug Fixes & Natural Egyptian Copy (`347f9b9` + Day 12 closure fixes):**
  - **ADR-ENV-17** approved in `docs/DECISIONS.md` and synced to `docs/CONTRACTS.md` (`§7`, `§8`).
  - **36/36 Smart Tier-2 Activity Fallback:** Updated `CharacterSceneResolver.candidateKeys` (`lib/providers/character_scene_provider.dart`), `BetweenUsWidgetHelper.kt`, and `BetweenUsWidget.swift` (`sleeping → calm`, `break + upset → sad`, `break → happy`, `relaxing → happy`, others → `normal`, then legacy `_normal`, then `base`) so zero `(activity × mood)` combinations drop unexpectedly to `base`.
  - **Android Release APK Widget Resource Fix:** Replaced dynamic `resources.getIdentifier(...)` in `BetweenUsWidgetHelper.kt` with a static compile-time `when (sceneKey)` map referencing all 22 core `R.drawable.*` IDs so AAPT includes every scene drawable in `resources.arsc`.
  - **Home Request Banner + Auto-Scroll:** Moved `InteractionRequestBanner` and `InteractionRequestStatusBanner` directly under the Hero Character Card in `home_screen.dart` with `_heroCardKey` + `Scrollable.ensureVisible` on `_activeMoment`.
  - **Reduce Motion Hero-Card Lock Fix:** Fixed `InteractionMomentStage` (`lib/shared/animations/interaction_moment.dart`) so when `animate == false` (or flips `true → false` mid-flight), a one-shot timer fires `onCompleted` after `_duration` (`1100ms`/`1200ms`) instead of freezing the Hero Card permanently.
  - **Natural Egyptian Avatar-Aware Copy:** Rewrote robotic Arabic copy to natural Egyptian (`بينّا 🤍`, `مع {name} 🤍`, `في الشغل`/`في الجامعة`, `شغال على حاجة`/`مشغولة في البيت`, `باخد بريك`, `رايق`/`رايقة`, `تقدر ترد؟`/`تقدري تردي؟`, warm greetings) using a strict non-inverted naming convention (`base = boy`, `_girl = girl`; 199 keys in exact AR/EN parity).
  - **Repo Hygiene:** Added `.claude/worktrees/` to `.gitignore`.

---

## 2. Verification Evidence

- `dart run tool/sync_character_assets.dart --dry-run` → `✓ 26 scenes validated`.
- `flutter analyze --no-pub` → `No issues found!`.
- `flutter test --no-pub test/unit test/widget_test.dart test/widget` → **239/239 All tests passed!** (including `day12_phase1_fixes_test.dart` covering 36/36 fallback matrix, 22/22 `R.drawable.*` Kotlin guard, AR/EN parity & zero `_boy` suffix guard, and `day11_interaction_moment_test.dart` covering Reduce Motion auto-complete).
- Release APK (`build/app/outputs/flutter-apk/app-release.apk`):
  - `resources.arsc` verified: **22/22 core scene drawables present** (`boy_studying_normal`, `girl_sleeping_calm`, `together_studying`, etc.).
  - Live verified on **`RMX2170` (`326b22a7`)** + **`emulator-5554`**:
    - `نايمة · متضايقة` renders `girl_sleeping_calm.png` (not `base`).
    - Incoming `طلب منك حضن 🤍` banner appears immediately under Hero Card with zero scrolling; tapping `قبول` plays the moment directly in view.
    - Pinned Medium Widget on `RMX2170` launcher page 3 renders `girl_sleeping_calm.png` (`نايمة · متضايقة`) and `boy_studying_normal.png` (`بذاكر · عادي`) as transparent `72dp` silhouettes.

---

## 3. Honest Unverified / Deferred Items

- **iOS (`BetweenUsWidget.swift` & IPA):** Unverified on Windows (no Mac/iPhone).
- **Android Small Widget on Launcher:** Compiled and unit-tested, not pinned on `RMX2170` (only Medium Widget is pinned).
- **Phase 2 (`ADR-ENV-18` In-App Outfit Color Switcher + Custom `#HEX`):** Intentionally paused pending redesigned **Gate 0** that explicitly measures **face/chin/neck skin bleed** (not just hair) on a zoomed visual contact sheet before any DB/UI work.
- **Final Release APK Rebuild & Confirm Email:** Pending after final feature closure (including Reduce Motion fix rebuild before final distribution and re-enabling Confirm email in Supabase Auth).
