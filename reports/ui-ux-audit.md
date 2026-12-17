# Between Us (`بينّا`) — Comprehensive UI/UX & Design Quality Audit

**Audit Mode:** AUDIT-FIRST (Read-Only Inspection — Zero Application Code Modified)  
**Audit Date:** 2026-12-16  
**Target Version:** `1.0.0+2` (`pubspec.yaml`)  
**Devices Inspected:**
- **Physical Android (`326b22a7` — `RMX2170`):** `1080×2400`, `480 dpi` (override `493 dpi`), signed in as **Tasbeeh (Girl)**, Medium Home-Screen Widget pinned.
- **Android Emulator (`emulator-5554` — `sdk_gphone16k_x86_64`):** `1080×2400`, `480 dpi`, signed in as **Mohamed (Boy)**.

---

## 1. Executive Summary

**Between Us (`بينّا`)** is a warm, intimate, couples-only Flutter companion app with a paired Android Home-Screen Widget (`AppWidgetProvider` + `home_widget`). Visually and emotionally, the app already succeeds at its core promise: custom hand-crafted character illustrations with live outfit recoloring, Egyptian Arabic copy tailored per gender (`base = boy`, `_girl` suffix), Together Mode scenes, and an interactive home-screen widget that lets the partner accept or decline a hug/kiss directly from the launcher.

However, a full visual inspection of **26 live screenshots** across Dark mode, Light mode, and the Android Home-Screen Widget reveals **craft, hierarchy, and surface-harmony gaps** that keep the experience from feeling truly polished:

1. **Dark-Mode Surface Clash (System-Wide):** `StarryTokens.dark` pairs a deep navy-to-pine-teal backdrop (`#082674 → #0F4456`) and teal glass cards (`#0F4456` @ 88%) with a saturated violet `sheetSurface` (`#463181`) for bottom sheets. Bottom sheets look like they belong to a different color family than the cards beneath them.
2. **Emoji-as-Structural-Icons & Redundant Iconography:** The greeting header displays a double sun (`☀️ ... ☀️`), and the Interactions card, Quick Presets, and Sweet Jar categories rely on system emojis (`🫂`, `💋`, `✨`, `📚`, `🌙`) instead of cohesive vector/custom iconography, causing inconsistent baseline alignment and platform rendering.
3. **Horizontal Clipping Without Scroll Affordance:** `اختصارات سريعة` (Quick Presets), `رسايل صغيرة` (Quick Picks), and Sweet Jar filter chips clip the third/fourth chip mid-word at the left viewport edge with only a faint fade and no clear scroll cue.
4. **Sparse Utility & Emotional Detail Screens:** `/interaction_detail/:id` (`أنا هنا جنبك`) and `WelcomeEnvelopeScreen` show a small centered card with a generic icon (or English `"Welcome"` fallback inside an Arabic RTL flow), missing an opportunity to use the app's strongest asset — its character illustrations.
5. **Android Widget Spacing & Overlap:** In Together Mode (`21_widget_together_normal.png`), partner names/dots sit flush against the wooden desk edge while the bottom ~25% of the widget is empty; in pending-request mode (`22_widget_pending_hug.png`), the layout switches abruptly from Together Mode to side-by-side.
6. **Flutter Rebuild Scope:** `HomeScreen.build()` holds **16 `ref.watch(...)` subscriptions** at the root, rebuilding the entire scroll view on any status, note, or outfit color change.

### Official Design Review Scores (`0–4` Rubric — Never Inflated)

Per `.agents/skills/design-review/references/review-rubric.md`, each screen is scored on the **0–4** scale (`0/4 Broken`, `1/4 Significant rework`, `2/4 Needs work`, `3/4 Solid, with specific tweaks`, `4/4 Ship-ready`), where fix cost decides ties:

| Surface / Screen | Score (0–4) | Band Label | Highest-Priority Fix |
|---|---|---|---|
| **Home Screen (Dark & Light)** | **2/4** | Needs work | Unify Dark-mode surfaces, tighten Hero card density, fix clipped chips |
| **Android Home-Screen Widget** | **3/4** | Solid, with specific tweaks | Rebalance vertical padding and prevent desk-edge text collision |
| **Outfit Color Customizer** | **3/4** | Solid, with specific tweaks | Harmonize sheet surface (`#463181` → deep navy/indigo) and contrast-check swatches |
| **Sweet Jar & Add Sheet** | **3/4** | Solid, with specific tweaks | Replace emoji category icons and add scroll affordance on filter chips |
| **Settings & Notifications** | **2/4** | Needs work | Add confirmation/picker for Language & Theme rows instead of accidental 1-tap toggle |
| **Profile Screen** | **2/4** | Needs work | Give `Delete Account` distinct destructive styling; separate primary vs destructive actions |
| **Welcome Envelope & Interaction Detail** | **2/4** | Needs work | Replace generic icons / `"Welcome"` English fallback with character scenes & RTL copy |
| **Splash & Kiss Variant Sheet** | **3/4** | Solid, with specific tweaks | Align Kiss sheet surface with Dark backdrop and replace emoji icon |

> **Supplementary `0–10` Scorecard** (separate from the official `0–4` Design Review rubric): **7.1 / 10** overall — see Section 6 for the per-dimension breakdown.

---

## 2. Project Discovery & Design System Inventory

### Technology Stack (`pubspec.yaml` & `CLAUDE.md`)
- **Framework:** Flutter (`sdk: ^3.13.5`, Material 3 enabled via `useMaterial3: true`).
- **State Management:** `flutter_riverpod: 2.6.1`.
- **Routing:** `go_router: ^18.1.4` (`lib/core/routing/routes.dart`).
- **Backend / Realtime / Push:** `supabase_flutter: ^2.18.3`, `firebase_core: ^5.2.0`, `firebase_messaging: ^17.1.0`.
- **Motion & Native Integration:** `flutter_animate: ^4.5.2`, `lottie: ^3.8.2`, `home_widget: ^0.10.0`.
- **Typography:** `Tajawal` (body/UI) and `BalooBhaijaan2` (display/headers).

### Design Tokens (`lib/core/theme/colors.dart` & `lib/core/theme/starry_tokens.dart`)
- **Spacing Scale (`AppSpacing`):** Strictly locked to `8`, `12`, `16`, `24` logical px (enforced by `test/unit/day10_design_system_test.dart`).
- **Corner Radii (`AppRadius`):** `control = 16`, `pill = 999`.
- **Minimum Touch Target:** `kMinTouchTarget = 48` dp.
- **Palette (`AppColors`):**
  - `midnightNavy` (`#082674`), `deepPineTeal` (`#0F4456`), `deepTwilightPurple` (`#463181`), `primaryLavender` (`#9681D9`), `lightLavenderText` (`#D7CBFB`), `royalBlue` (`#3365CA`), `calmTeal` (`#2C7B91`).
  - Dark text: `darkText` (`#F5F3FF`), `darkMutedText` (`#D5D1EC`).
  - Light mode: `lightBackground` (`#F6F4FC`), `lightCard` (`#FFFFFF`), `lightText` (`#1B1438`), `lightMutedText` (`#4A4268`), `lightBorder` (`#D6CFF2`).

### Static Verification Snapshot (Read-Only)
- `flutter analyze --no-pub`: **0 issues** (`No issues found!`, exit code 0).
- `flutter test --no-pub test/unit/day10_design_system_test.dart`: **21/21 passed** (verified WCAG >= 4.5:1 text contrast and >= 3:1 control border / status dot contrast across Dark and Light tokens).

---

## 3. Design Skills Applied

1. **UI/UX Pro Max (`.agents/skills/ui-ux-pro-max`)** — queried across `--domain style`, `--domain ux`, `--domain color`, and `--stack flutter`:
   - Applied `dark-mode-oled` and twilight guidance: deep navy surfaces, restrained glow (`<= 25%` alpha), `>= 4.5:1` text contrast, and `reduced-motion` support.
   - Applied Flutter stack intelligence: `Theme.of(context)` + `ThemeExtension`, `Semantics`, `48dp` Android / `44pt` iOS touch targets with `>= 8px` gap, `RepaintBoundary` isolation for continuous animations, `const` constructors, and avoiding structural emojis in favor of vector icons (`Icons` / SVG).
2. **Design Review (`.agents/skills/design-review`)** — installed from `https://github.com/humbleteam/design-review` and applied verbatim:
   - Loaded `references/review-rubric.md` before scoring.
   - Used the **0–4** scoring bands with the **fix-cost tie-break rule** (rebuild / restructure / craft pass / 1–3 discrete fixes / nothing material).
   - Capped each screen critique at **<= 6 ranked issues**, formatted strictly as **Before / After / Why** with **one concrete citation** per issue (Nielsen Heuristic `#1–#10`, WCAG 2.2 SC, or Material Design 3 / Apple HIG) and a closing **Fix this first:** paragraph.

---

## 4. Visual Inspection Coverage & Limitations

### Captured & Inspected Screenshots (`artifacts/ui-review/` — 26 Verified PNGs)

| # | File | Device / Mode | Screen / State |
|---|---|---|---|
| 01 | [01_splash_dark.png](file:///f:/dev/us/artifacts/ui-review/01_splash_dark.png) | Emulator · Dark | Android 12+ Splash icon transition (`#082674` + crescent & hearts) |
| 02 | [02_home_girl_top_dark.png](file:///f:/dev/us/artifacts/ui-review/02_home_girl_top_dark.png) | RMX2170 · Dark | Girl Home top (Together Mode + incoming Hug banner) |
| 03 | [03_home_girl_status_dark.png](file:///f:/dev/us/artifacts/ui-review/03_home_girl_status_dark.png) | RMX2170 · Dark | Girl Home status card (gendered activities, mood, availability) |
| 04 | [04_home_boy_top_together_dark.png](file:///f:/dev/us/artifacts/ui-review/04_home_boy_top_together_dark.png) | Emulator · Dark | Boy Home top (`together_sad` / `تخطي` overlay + status banner) |
| 05 | [05_home_boy_interactions_notes_dark.png](file:///f:/dev/us/artifacts/ui-review/05_home_boy_interactions_notes_dark.png) | Emulator · Dark | Boy Home Interactions + Little Notes section |
| 06 | [06_outfit_customizer_girl_dark.png](file:///f:/dev/us/artifacts/ui-review/06_outfit_customizer_girl_dark.png) | RMX2170 · Dark | Girl Outfit Customizer (`الطرحة` / `البنطلون/التنورة` / `البلوفر`) |
| 07 | [07_outfit_customizer_boy_dark.png](file:///f:/dev/us/artifacts/ui-review/07_outfit_customizer_boy_dark.png) | Emulator · Dark | Boy Outfit Customizer (`الهودي` / `البنطلون` + HEX field) |
| 08 | [08_kiss_variant_sheet_dark.png](file:///f:/dev/us/artifacts/ui-review/08_kiss_variant_sheet_dark.png) | Emulator · Dark | Kiss variant bottom sheet (`على الخد` / `على الرأس`) |
| 09 | [09_incoming_request_banner_girl_dark.png](file:///f:/dev/us/artifacts/ui-review/09_incoming_request_banner_girl_dark.png) | RMX2170 · Dark | Incoming Hug banner (`طالب منك حضن 🤍`) |
| 10 | [10_sweet_jar_dark.png](file:///f:/dev/us/artifacts/ui-review/10_sweet_jar_dark.png) | Emulator · Dark | Sweet Jar screen (filter chips, draw button, note cards, FAB) |
| 11 | [11_sweet_jar_add_sheet_dark.png](file:///f:/dev/us/artifacts/ui-review/11_sweet_jar_add_sheet_dark.png) | Emulator · Dark | Sweet Jar Add Note bottom sheet |
| 12 | [12_settings_top_dark.png](file:///f:/dev/us/artifacts/ui-review/12_settings_top_dark.png) | Emulator · Dark | Settings top (Profile, Outfit Colors, Language, Theme, Toggles) |
| 13 | [13_settings_bottom_dark.png](file:///f:/dev/us/artifacts/ui-review/13_settings_bottom_dark.png) | Emulator · Dark | Settings bottom (Together mode, Welcome Envelope, Unpair, Sign Out) |
| 14 | [14_profile_dark.png](file:///f:/dev/us/artifacts/ui-review/14_profile_dark.png) | Emulator · Dark | Profile screen (**Note:** captured in **English LTR** due to Settings scroll state; Arabic RTL restored immediately after) |
| 15 | [15_notifications_dark.png](file:///f:/dev/us/artifacts/ui-review/15_notifications_dark.png) | Emulator · Dark | Notifications preferences screen |
| 16 | [16_welcome_envelope_closed_dark.png](file:///f:/dev/us/artifacts/ui-review/16_welcome_envelope_closed_dark.png) | Emulator · Dark | Welcome Envelope closed state |
| 17 | [17_welcome_envelope_opened_dark.png](file:///f:/dev/us/artifacts/ui-review/17_welcome_envelope_opened_dark.png) | Emulator · Dark | Welcome Envelope opened state (`"Welcome"` English text inside Arabic UI) |
| 18 | [18_home_boy_top_light.png](file:///f:/dev/us/artifacts/ui-review/18_home_boy_top_light.png) | Emulator · Light | Boy Home top in Light mode (`together_studying`) |
| 19 | [19_home_boy_interactions_light.png](file:///f:/dev/us/artifacts/ui-review/19_home_boy_interactions_light.png) | Emulator · Light | Boy Home Interactions & Little Notes in Light mode |
| 20 | [20_sweet_jar_light.png](file:///f:/dev/us/artifacts/ui-review/20_sweet_jar_light.png) | Emulator · Light | Sweet Jar in Light mode |
| 21 | [21_widget_together_normal.png](file:///f:/dev/us/artifacts/ui-review/21_widget_together_normal.png) | RMX2170 · Launcher | Medium Widget in Together Mode (`together_studying`) |
| 22 | [22_widget_pending_hug.png](file:///f:/dev/us/artifacts/ui-review/22_widget_pending_hug.png) | RMX2170 · Launcher | Medium Widget with incoming Hug request (`قبول` / `مش دلوقتي`) |
| 23 | [23_widget_animated_hug.png](file:///f:/dev/us/artifacts/ui-review/23_widget_animated_hug.png) | RMX2170 · Launcher | Medium Widget after accepting Hug (`حضن دافي بينكم` + `together_hug`) |
| 24 | [24_widget_animated_sad.png](file:///f:/dev/us/artifacts/ui-review/24_widget_animated_sad.png) | RMX2170 · Launcher | Medium Widget after declining Hug (`مش دلوقتي، بس لسه بينكم` + `together_sad`) |
| 25 | [25_widget_animated_cheerup.png](file:///f:/dev/us/artifacts/ui-review/25_widget_animated_cheerup.png) | RMX2170 · Launcher | Medium Widget after `فرفشي` (`فرفشي ✨ أنا جنبك` + sparkles) |
| 26 | [26_interaction_detail_im_here_dark.png](file:///f:/dev/us/artifacts/ui-review/26_interaction_detail_im_here_dark.png) | Emulator · Dark | `/interaction_detail/:id` (`أنا هنا جنبك` with generic purple heart) |

### Explicitly Not Inspected (Honest Coverage Boundaries)
- **Uninspected Routes:** `/auth/login`, `/auth/signup`, `/onboarding/character`, `/onboarding/name`, `/onboarding/dob`, `/pairing/choice`, `/pairing/create`, `/pairing/join` (both devices are already signed in and paired on live accounts; signing out was avoided to preserve live session state).
- **Uninspected Platforms & Form Factors:** **iOS app & WidgetKit** (no macOS / Xcode / physical iPhone available in this environment), **Small Android Widget** (`2×2`), **Tablet (`>= 600dp`)**, and **Landscape orientation**.

---

## 5. Screen-by-Screen Design Review (`0–4` Official Rubric)

### Home Screen (Dark & Light) - score 2/4

Evaluated across `02_home_girl_top_dark.png`, `03_home_girl_status_dark.png`, `04_home_boy_top_together_dark.png`, `05_home_boy_interactions_notes_dark.png`, `18_home_boy_top_light.png`, and `19_home_boy_interactions_light.png`.

#### 1. Clipped horizontal chips lack scroll affordance
- **Before:** In `02_home_girl_top_dark.png` and `05_home_boy_interactions_notes_dark.png`, the third chip in `اختصارات سريعة` (`في الجامعة` / `في محل العطور`) and `رسايل صغيرة` (`اشرب...`) is cut off mid-word at the left edge with only a faint opacity fade.
- **After:** Replace horizontal `ListView` fade-clipping with a `Wrap` layout (2–3 balanced chips per row) or add a visible trailing chevron/scroll indicator with `16px` end padding so no chip label is cut mid-word.
- **Why:** Nielsen heuristic #6 - Recognition rather than recall: partially clipped labels hide available actions and force users to guess whether horizontal scrolling exists.

#### 2. Double sun icon in morning greeting header
- **Before:** `02_home_girl_top_dark.png` and `18_home_boy_top_light.png` render two sun icons flanking `"صباح الفل يا جميلة"` / `"صباح الفل"` — a `Icons.wb_sunny_outlined` vector icon on the right and a yellow `☀️` emoji on the left.
- **After:** Remove the duplicate `☀️` emoji from the greeting ARB string and keep only the single themed vector sun/moon icon aligned beside the greeting.
- **Why:** Nielsen heuristic #8 - Aesthetic and minimalist design: duplicate decorative icons add visual noise without conveying extra state.

#### 3. System emojis used as structural icons in Interactions & Quick Presets
- **Before:** In `05_home_boy_interactions_notes_dark.png` and `19_home_boy_interactions_light.png`, action chips (`حضن 🫂`, `بوسة 💋`, `فرفشي ✨`, `بفكر فيكي 💭`, `تصبحي على خير 🌙`) mix inconsistent OS emoji glyphs with Material outlined icons (`AppBar`, `Send`).
- **After:** Replace emoji glyphs on interactive buttons with crisp, monochrome/tinted `Icons` or custom SVG icons matching the `1.5–2px` stroke weight of the AppBar icons.
- **Why:** Nielsen heuristic #4 - Consistency and standards: mixing platform-dependent raster emojis with vector line icons breaks visual cohesion across Android OEMs and iOS.

#### 4. Lottie raincloud overlaps characters in Together Sad state
- **Before:** In `04_home_boy_top_together_dark.png`, the `together_sad` Lottie animation places a translucent white cloud directly over the center gap and edges of both characters' faces/shoulders.
- **After:** Offset the Lottie raincloud/sparkle layer `24–32dp` higher into the upper sky area of the hero frame or reduce central opacity to `0.0` around the character bounding box.
- **Why:** Nielsen heuristic #8 - Aesthetic and minimalist design: overlapping animation layers obscure the expressive facial art that communicates emotional state.

#### 5. Hero card footer repeats partner identity unnecessarily
- **Before:** In `02_home_girl_top_dark.png`, the Hero card displays `Mohamed` above the partner status column AND repeats `مع Mohamed 🤍` at the bottom of the same card.
- **After:** Keep `مع Mohamed 🤍` only when `together` illustration is active without the split columns, or replace the redundant footer with the live sync timestamp (`آخر تحديث من ...`).
- **Why:** Nielsen heuristic #8 - Aesthetic and minimalist design: repeating the same name twice inside one card increases vertical height without adding information.

#### 6. Availability row wraps awkwardly with 3 items
- **Before:** In `04_home_boy_top_together_dark.png`, `أقدر أرد؟` puts `فاضي` + `هرد بعدين` on row 1 and leaves `مشغول شوية` alone on row 2, creating an unbalanced orphan chip.
- **After:** Use equal-width 3-column `Row` chips (or a balanced 2×2 grid once `تقدر ترن عليّ` is added per Blueprint B) so every row is visually symmetrical.
- **Why:** Material Design 3 - Layout & alignment: orphan wrapped chips create uneven whitespace and weaken scannability.

**Fix this first:** Replace the clipped horizontal chip lists (`اختصارات سريعة` and `رسايل صغيرة`) with `Wrap` or visibly bounded rows and remove the duplicate greeting sun icon — both ship in under an hour and immediately clean up the top fold in both Dark and Light modes.

---

### Android Home-Screen Widget - score 3/4

Evaluated across `21_widget_together_normal.png`, `22_widget_pending_hug.png`, `23_widget_animated_hug.png`, `24_widget_animated_sad.png`, and `25_widget_animated_cheerup.png`.

#### 1. Together-mode labels sit too close to desk edge while bottom 25% is empty
- **Before:** In `21_widget_together_normal.png`, `Mohamed` / `Tasbeeh` and their status dots touch the bottom edge of the wooden desk in `together_studying`, leaving roughly `40dp` of unused dark space below `لسه دلوقتي`.
- **After:** Increase `marginTop` between the Together illustration `ImageView` and the status row by `6–8dp` and center the vertical stack inside the widget container.
- **Why:** Material Design 3 - App Widgets: balanced vertical padding prevents text from colliding with illustration edges and utilizes widget bounds evenly.

#### 2. Pending request switches abruptly from Together Mode to side-by-side
- **Before:** `21_widget_together_normal.png` shows the unified `together_studying` scene, whereas `22_widget_pending_hug.png` splits the characters apart when a Hug request arrives, causing a jarring layout jump.
- **After:** Keep the Together illustration intact when Together Mode is active and overlay the compact `• طلب حضن` pill + `قبول` / `مش دلوقتي` buttons cleanly below it.
- **Why:** Nielsen heuristic #4 - Consistency and standards: preserving spatial layout continuity during state transitions reduces cognitive friction.

#### 3. Animated cheer-up pill mixes emoji and lacks action affordance
- **Before:** In `25_widget_animated_cheerup.png`, the top banner `فرفشي ✨ أنا جنبك` uses a small pill with no subtle tap hint to return the gesture (`بالمثل`) from the widget.
- **After:** Add a compact secondary action or tap-to-open-app hint in the pill subtitle while keeping `✕` dismiss at `48×48dp` touch target.
- **Why:** Nielsen heuristic #7 - Flexibility and efficiency of use: allowing quick acknowledgement directly from the widget saves an extra app launch.

*(List capped at 3 items because the widget is already in solid shape: `قبول` / `مش دلوقتي` RTL button placement, `✕` dismiss, and dynamic reaction art all work cleanly on `RMX2170`.)*

**Fix this first:** Add `6–8dp` vertical breathing room between the Together illustration and the `Mohamed` / `Tasbeeh` labels in the widget XML so text never touches the desk artwork.

---

### Outfit Color Customizer - score 3/4

Evaluated across `06_outfit_customizer_girl_dark.png` and `07_outfit_customizer_boy_dark.png`.

#### 1. Violet bottom-sheet background clashes with teal-navy Home cards
- **Before:** Both `06` and `07` render `sheetSurface` as `#463181` (`AppColors.deepTwilightPurple`), which clashes with the `#082674 → #0F4456` teal-navy backdrop visible behind the sheet scrim.
- **After:** Shift `StarryTokens.dark.sheetSurface` to a deep midnight indigo (`#0E1F4D` or `#13295C`) with a `1px` lavender top border so sheets feel native to the Starry Twilight backdrop.
- **Why:** Nielsen heuristic #4 - Consistency and standards: modal sheets should inherit the same surface hue family as the parent canvas.

#### 2. HEX input field sits on dark navy inside a purple sheet without visible contrast cue
- **Before:** In `06_outfit_customizer_girl_dark.png`, the `كود اللون (HEX)` box (`#2F3645`) has a thin border and floating label that blends slightly into `#463181`.
- **After:** Add a live color-swatch preview circle inside the HEX field prefix and lighten the outline token to `controlBorder` (`#D7CBFB` @ 65%).
- **Why:** Nielsen heuristic #1 - Visibility of system status: showing the parsed HEX swatch inside the input confirms valid input immediately.

#### 3. Preset swatches lack accessible labels/names
- **Before:** The 8 circular color swatches show no visible tooltip or `Semantics` color name when tapped, making it unclear which preset is selected until looking at the checkmark.
- **After:** Wrap each swatch with a descriptive `Semantics(label: colorName, selected: isSelected)` and increase the selected ring thickness from `2dp` to `3dp`.
- **Why:** WCAG 2.2 SC 1.4.1 (Use of Color) - color must not be the sole visual means of conveying a preset option to assistive technology.

*(List capped at 3 items because the customizer layout, live preview, per-piece tabs, and dual sliders are well structured.)*

**Fix this first:** Harmonize `StarryTokens.dark.sheetSurface` from `#463181` to deep midnight indigo so Outfit Customizer and all other bottom sheets match the rest of the Dark theme.

---

### Sweet Jar & Add Sheet - score 3/4

Evaluated across `10_sweet_jar_dark.png`, `11_sweet_jar_add_sheet_dark.png`, and `20_sweet_jar_light.png`.

#### 1. Category filter chips clip at the left edge without scroll cue
- **Before:** In `10_sweet_jar_dark.png` and `20_sweet_jar_light.png`, the 4th filter chip is partially visible and cut off on the left edge with no scroll indicator.
- **After:** Add `padding: EdgeInsets.symmetric(horizontal: 16)` with a subtle horizontal scroll fade mask and slightly tighter chip horizontal padding (`12px`) so at least 3.5–4 chips fit cleanly.
- **Why:** Nielsen heuristic #6 - Recognition rather than recall: users must be able to see that more category filters exist.

#### 2. Empty-state/test notes show raw placeholder strings (`SSSSS`, `SS`) without card hierarchy
- **Before:** In `10_sweet_jar_dark.png`, note cards place the category pill (`💛 عام`) on the top-right and Edit/Delete icons on the top-left, leaving the note body (`SSSSS`) single-line and visually lighter than the action buttons.
- **After:** Increase note body typography to `16sp` medium (`lineHeight: 1.45`) and reduce Edit/Delete icon prominence (`opacity: 0.75`) so the heartfelt message is the clear focal point.
- **Why:** Nielsen heuristic #8 - Aesthetic and minimalist design: content should visually outrank secondary management controls.

#### 3. Add Sheet inherits the `#463181` violet surface clash & emoji chips
- **Before:** `11_sweet_jar_add_sheet_dark.png` uses the same `#463181` sheet surface and mixes system emojis (`💛`, `🤍`, `🫂`, `📚`, `☀️`) inside category chips.
- **After:** Apply the unified midnight-indigo sheet surface and use consistent vector icons for categories.
- **Why:** Nielsen heuristic #4 - Consistency and standards: uniform surface and icon systems keep modals cohesive with the main screen.

*(List capped at 3 items because the Sweet Jar flow, `سحب رسالة` CTA, and `إضافة رسالة` FAB are clear and responsive.)*

**Fix this first:** Boost note body text hierarchy (`16sp` primary weight) and dim secondary Edit/Delete icons so the couple's messages are the visual hero of every card.

---

### Settings & Notifications - score 2/4

Evaluated across `12_settings_top_dark.png`, `13_settings_bottom_dark.png`, and `15_notifications_dark.png`.

#### 1. Language and Appearance rows toggle immediately on single tap without a picker
- **Before:** In `12_settings_top_dark.png`, tapping `اللغة` (`العربية`) or `المظهر` (`داكن`) immediately flips the entire app language or theme with no confirmation or option sheet (observed live when an accidental tap switched the app to English).
- **After:** Open a compact modal bottom sheet (`العربية` / `English`, and `داكن` / `فاتح` / `Modern Twilight`) with radio selection instead of blind 1-tap cycling.
- **Why:** Nielsen heuristic #5 - Error prevention: global state changes (especially switching app language) should require explicit choice rather than a 1-tap toggle.

#### 2. `فك الربط` (Unpair) and `تسجيل الخروج` (Sign Out) sit close together with no section gap
- **Before:** In `13_settings_bottom_dark.png`, `فك الربط` (red-tinted container) and `تسجيل الخروج` (outlined button) sit immediately below `إعادة عرض ظرف الترحيب` in the same scroll group.
- **After:** Add a `24dp` section divider and subtle `"الحساب"` / `"منطقة الخطر"` label above `فك الربط` and `تسجيل الخروج`.
- **Why:** Nielsen heuristic #5 - Error prevention: separating destructive account actions from routine preferences prevents mis-taps.

#### 3. Notifications screen mixes switch states with no clear "disabled" explanation
- **Before:** In `15_notifications_dark.png`, the bottom banner says `الإشعارات شغّالة على موبايلك 🤍`, while the top banner explains independence from `فاضي / هرد بعدين / مشغول`, creating two stacked info boxes competing with the 3 toggles.
- **After:** Merge the system permission status into a compact trailing badge in the header or footer and keep only one concise info callout at the top.
- **Why:** Nielsen heuristic #8 - Aesthetic and minimalist design: two separate informational banners dilute focus on the three notification switches.

#### 4. `إخفاء النشاط مؤقتًا` subtitle wraps to 2–3 lines, inflating row height
- **Before:** In `12_settings_top_dark.png`, `إخفاء النشاط مؤقتًا`, `تقليل الحركة`, and `وضع مع بعض` each wrap to 2–3 lines, making the first Settings card span almost the entire viewport.
- **After:** Tighten each toggle subtitle to a crisp 1-line summary (<= 8 words) so all primary settings fit cleanly without excessive scrolling.
- **Why:** Material Design 3 - Lists: two-line list items scan faster and maintain predictable row rhythm.

**Fix this first:** Replace the 1-tap toggle on `اللغة` and `المظهر` with a selection bottom sheet so users cannot accidentally flip the app language while scrolling.

---

### Profile Screen - score 2/4

Evaluated from `14_profile_dark.png` *(captured in English LTR mode; Arabic RTL layout was not separately captured for this screen)*.

#### 1. `Delete Account` uses identical neutral styling as a secondary button
- **Before:** In `14_profile_dark.png`, `Delete Account` (`OutlinedButton`) uses the same white/lavender text and teal-navy border as non-destructive outlined buttons elsewhere in the app, sitting `16dp` directly beneath `Save`.
- **After:** Move `Delete Account` down with a `24–32dp` spacer and style its text and border with `errorText` (`#FFD6DD`) / `errorBorder` (`#4A1D2C` tint) to clearly signal irreversibility.
- **Why:** Nielsen heuristic #5 - Error prevention: destructive actions must be visually distinct and spatially separated from primary save actions.

#### 2. Character selector pills (`Mohamed (Boy)` / `Tasbeeh (Girl)`) lack active fill contrast
- **Before:** The selected segment (`Mohamed (Boy)`) uses muted teal (`#2C7B91` @ low contrast) while the unselected segment uses dark navy, making the active state rely heavily on the small checkmark.
- **After:** Use `accent` (`#9681D9`) or a crisp `2px` `lightLavenderText` border on the selected segment with bold weight.
- **Why:** WCAG 2.2 SC 1.4.11 (Non-text Contrast) - active selection state indicators should achieve >= 3:1 contrast against adjacent surfaces.

#### 3. `Birth date (optional)` card has excessive empty vertical space
- **Before:** In `14_profile_dark.png`, the `Birth date (optional)` card puts the icon + title on line 1 and `Choose date` aligned far right/bottom on line 2, leaving a large hollow gap in the middle.
- **After:** Align `Choose date` inline as a trailing chip/button on the same row (`ListTile` style) to match the compact `Display name` field above it.
- **Why:** Nielsen heuristic #8 - Aesthetic and minimalist design: removing dead card height keeps `Save` comfortably above the bottom gesture bar.

**Fix this first:** Restyle `Delete Account` with destructive error tokens (`errorSurface` / `errorText`) and separate it from `Save` by `24–32dp`.

---

### Welcome Envelope & Interaction Detail - score 2/4

Evaluated across `16_welcome_envelope_closed_dark.png`, `17_welcome_envelope_opened_dark.png`, and `26_interaction_detail_im_here_dark.png`.

#### 1. Welcome Envelope displays English `"Welcome"` inside an Arabic RTL flow
- **Before:** In `17_welcome_envelope_opened_dark.png`, the AppBar (`رسالة مستنياني`) and CTA (`يلا على مساحتنا`) are Arabic, while the opened letter card renders `"Welcome"` in English.
- **After:** Localize the default welcome note or provide a warm Egyptian Arabic message (`"نورتي مساحتنا 🤍"`) when no custom English message is stored.
- **Why:** Nielsen heuristic #2 - Match between system and the real world: mixing English placeholder copy into an intimate Arabic card breaks immersion.

#### 2. Both screens waste ~65% of the viewport on empty backdrop
- **Before:** `16_welcome_envelope_closed_dark.png`, `17_welcome_envelope_opened_dark.png`, and `26_interaction_detail_im_here_dark.png` render a small `~260dp` centered box floating in a full-height empty navy gradient.
- **After:** Add a warm character illustration (e.g., `together_hug` or `im_here` comforting scene per Blueprint A), subtle partner timestamp, and a quick `"رد بحاجة حلوة"` / `"بالمثل 🤍"` action below the card on `/interaction_detail/:id`.
- **Why:** Nielsen heuristic #8 / emotional craft: deep-linking from a notification into `/interaction_detail/:id` should feel like an intimate moment, not an empty placeholder card.

#### 3. Generic icon replaces character art on `"أنا هنا جنبك"`
- **Before:** `26_interaction_detail_im_here_dark.png` shows a generic purple `Icons.favorite` above `🤍 أنا هنا جنبك`.
- **After:** Pair `im_here` with a comforting illustration (see Blueprint A in Section 9).
- **Why:** Nielsen heuristic #2 - Match between system and the real world: warm bespoke art communicates emotional presence far better than a stock Material heart.

**Fix this first:** Localize `"Welcome"` in the opened envelope and enrich `/interaction_detail/:id` with a character scene and a quick reply CTA (`بالمثل 🤍`).

---

### Splash & Kiss Variant Sheet - score 3/4

Evaluated across `01_splash_dark.png` and `08_kiss_variant_sheet_dark.png`.

#### 1. Kiss Variant Sheet shares the Dark-mode `#463181` violet clash and emoji header
- **Before:** `08_kiss_variant_sheet_dark.png` renders `تختار بوسة فين؟ 💋` on `#463181` with a red raster kiss emoji in both the header and `على الخد`.
- **After:** Use the unified midnight-indigo sheet surface and replace the emoji with a cohesive custom heart/kiss vector icon.
- **Why:** Nielsen heuristic #4 - Consistency and standards: unified sheet surfaces and vector icons eliminate modal visual jarring.

*(List capped at 1 item because `01_splash_dark.png` and `08_kiss_variant_sheet_dark.png` are clean, fast, and unambiguous — the screen is in good shape.)*

**Fix this first:** Update `StarryTokens.dark.sheetSurface` so `08_kiss_variant_sheet_dark.png` inherits the unified Dark palette automatically.

---

## 6. Supplementary Dimension Scorecard (`0–10`, Separate from `0–4` Rubric)

> **Note:** This `0–10` breakdown is a supplementary product-design scorecard for tracking craft across dimensions. It does **not** replace or alter the official `0–4` Design Review scores above.

| Dimension | Score (/10) | Evidence Summary |
|---|---|---|
| **Visual Identity & Illustration Craft** | **8.5 / 10** | Custom 512×512 transparent character scenes + live per-piece outfit recoloring are standout; docked for unused illustrations on `/interaction_detail/:id` and `together_sad` Lottie overlap. |
| **Color & Surface Harmony** | **6.0 / 10** | Light mode (`18`–`20`) is crisp; Dark mode suffers from `#463181` purple sheets clashing with `#0F4456` teal cards. |
| **Typography & Copywriting** | **7.5 / 10** | `Tajawal` + `BalooBhaijaan2` + Egyptian gender-aware copy feel warm; docked for `"Welcome"` English fallback (`17`) and clipped chip labels (`02`, `05`, `10`). |
| **Layout Hierarchy & Density** | **6.5 / 10** | Hero card repeats partner name and stacks many pills; Welcome/Detail screens under-utilize vertical space; Availability row has 1 orphan chip. |
| **Accessibility & Contrast** | **7.5 / 10** | `day10_design_system_test.dart` guarantees `>= 4.5:1` text and `>= 3:1` borders; `Delete Account` lacks destructive differentiation and color swatches lack semantic labels. |
| **Android Widget Experience** | **8.0 / 10** | Live pending Hug accept/decline + reaction art (`22`–`25`) works smoothly; needs `6–8dp` desk-edge breathing room in Together Mode (`21`). |
| **Overall Supplementary Score** | **7.1 / 10** | Strong emotional core; ready for a focused polish + Blueprint A/B/C upgrade pass. |

---

## 7. Accessibility & RTL/LTR Audit

- **Contrast Compliance (Verified):** `test/unit/day10_design_system_test.dart` (21/21 passing) mathematically enforces `>= 4.5:1` contrast for primary/secondary/accent/error text and `>= 3:1` for control borders and availability dots across all ambience backdrops in Dark and Light themes.
- **Touch Targets:** `kMinTouchTarget = 48` dp is respected on primary buttons, chips, and AppBar icons (`144×144 px` = `48×48 dp` @ 3x in `emu.xml`).
- **RTL/LTR Mirroring:** AppBar icons, back arrows, chip wrap direction, and Android widget `قبول` / `مش دلوقتي` buttons mirror accurately between Arabic RTL and English LTR.
- **Gaps Found:**
  1. `Profile` `Delete Account` lacks destructive visual cues (WCAG 2.2 / error prevention).
  2. Outfit color swatches rely solely on color + thin ring without `Semantics` color names (WCAG 2.2 SC 1.4.1).
  3. `17_welcome_envelope_opened_dark.png` renders English `"Welcome"` inside an Arabic RTL screen.

---

## 8. Flutter UI Performance Audit

- **Verified Positive Patterns:**
  - `RepaintBoundary` is already applied at **6 sites** across continuous animations: `lib/shared/widgets/breathing_character.dart` (lines 3, 76), `lib/shared/widgets/day_night_ambience.dart` (lines 71, 135), and `lib/shared/widgets/sync_magic_connector.dart` (lines 99, 120).
- **Verified Performance Bottleneck:**
  - `lib/features/home/presentation/home_screen.dart` holds **16 `ref.watch(...)` calls** inside its top-level `build()` method (lines 239–252, 331–365, 762). Any update to `messagesProvider`, `interactionsProvider`, `myOutfitColorsProvider`, or `partnerStatusProvider` triggers a full rebuild of the entire `HomeScreen` widget tree instead of scoping rebuilds to the affected card.
- **Recommended Fixes (Awaiting Approval):**
  1. Extract `HeroCharactersCard`, `InteractionsSection`, and `LittleNotesSection` into `ConsumerWidget`s using `ref.watch(provider.select(...))` so note typing or outfit previews never rebuild the entire screen.
  2. Wrap `InteractionMoment` and `CelebrationBurst` overlays in `RepaintBoundary` so particle/Lottie frames do not invalidate the static cards underneath.
  3. Use `const` constructors on static section headers, dividers, and spacing boxes (`SizedBox(height: AppSpacing.s16)`).

---

## 9. User-Requested Enhancement Blueprints (PROPOSED ONLY — Awaiting Approval)

> **Important:** None of the changes below have been implemented. They are scoped blueprints ready for execution once approved.

### Blueprint A — Richer Illustration Utilization (e.g., `"أنا هنا جنبك"` `im_here`)
- **Problem Observed:** `26_interaction_detail_im_here_dark.png` (`أنا هنا جنبك`) and `16`/`17` (`WelcomeEnvelopeScreen`) show a generic Material heart/envelope icon inside an empty card instead of expressive character art.
- **Proposed Solution:**
  1. **Zero-Generation Immediate Upgrade:** Map `im_here`, `thinking_of_you`, and `good_night` on `/interaction_detail/:id` and `InteractionMoment` to curated existing scenes (`together_hug` / `together_sleeping` / `girl_sleeping_calm` / `boy_relaxing_happy`) with soft radial halo + partner message + `"بالمثل 🤍"` quick-reply CTA.
  2. **Optional V3 Bespoke Art Pass (if approved):** Generate 2–3 dedicated transparent 512×512 gesture/comfort scenes (e.g., `together_im_here` hand-holding/shoulder-comfort, `together_good_night` stargazing) following `ART_PROMPTS.md`, `PALETTE_LOCK`, and `tool/sync_character_assets.dart`.
- **Files Impacted (upon approval):** `lib/features/interactions/presentation/interaction_detail_screen.dart`, `lib/shared/animations/interaction_moment.dart`, `lib/features/pairing/presentation/welcome_envelope_screen.dart`, and optionally `assets/characters/`.

### Blueprint B — New `"تقدر ترن عليّ"` / `"تقدري ترني عليّ"` (`can_call`) Availability State
- **Problem Observed:** Currently `availability_status` has 3 values (`available`, `reply_later`, `do_not_disturb`), which leaves `"أقدر أرد؟"` (`04_home_boy_top_together_dark.png`) with an unbalanced 2+1 chip wrap and no explicit signal for *"I'm free for a voice/video call right now"*.
- **Contract & Backend Governance Required:** Because `availability_status` is a **frozen enum in `docs/CONTRACTS.md` & Supabase**, adding `can_call` requires:
  1. **ADR-ENV-22** in `docs/DECISIONS.md` + updating `docs/CONTRACTS.md` first.
  2. **Supabase Migration:** `ALTER TYPE public.availability_status ADD VALUE IF NOT EXISTS 'can_call';` (requires owner/approved remote push).
  3. **Flutter + Native Widget Parity:**
     - Add `AvailabilityStatus.canCall` in Dart (`lib/data/models/`), `StarryTokens.canCall` color token (e.g., crisp emerald/mint `#4DD0A1` on dark, `#147A58` on light, verified `>= 3:1` dot & `>= 4.5:1` label contrast in `day10_design_system_test.dart`).
     - Gender-aware ARB keys (`ar` & `en` parity):
       - Base (Boy): `"تقدري ترني عليّ"` / `"Call anytime"` (or `"Available to call"`).
       - `_girl` (Girl): `"تقدر ترن عليّ"`.
     - Balanced **2×2 grid** in `HomeScreen` (`فاضي`, `تقدري ترني عليّ`, `هرد بعدين`, `مشغول شوية`) — eliminating the orphan 3rd chip!
     - **Android & iOS Widgets:** Map `can_call` in `BetweenUsWidgetHelper.kt` and `BetweenUsWidget.swift` to a phone/green-mint status dot + compact label.

### Blueprint C — Optional "Modern Twilight" Sleek Theme Preset + Performance Polish
- **Goal:** Keep the existing **Dark (`داكن`)** and **Light (`فاتح`)** modes intact while introducing an optional 3rd preset — **"توايلايت مودرن" (`Modern Twilight`)** — that elevates the Dark aesthetic into a sleek, ultra-cohesive glassmorphic night palette, while also fixing the `#463181` Dark sheet clash.
- **Proposed Palette & Surface Architecture:**
  - **Fix existing `StarryTokens.dark`:** Change `sheetSurface` from `#463181` to `#102854` so Dark-mode bottom sheets match the `#082674 → #0F4456` backdrop.
  - **New `StarryTokens.modernTwilight` Preset:**
    - `backdropTop`: `#061338` (deep obsidian-navy) → `backdropBottom`: `#0D1B44` (midnight indigo — no teal shift).
    - `glassSurface`: `#13214E` @ `82%` alpha with crisp `1px` `glassBorder` (`#B5A4F5` @ `22%` alpha).
    - `sheetSurface`: `#152456` (seamless indigo-slate surface).
    - `accent`: `#A794F0` (`onAccent`: `#120D29`, `accentOnSurface`: `#E2D9FF`).
    - All tokens validated by `day10_design_system_test.dart` (`>= 4.5:1` text, `>= 3:1` borders).
  - **Settings Theme Picker Sheet:** Replace the 1-tap `المظهر` row with a 3-option modal sheet (`داكن` / `فاتح` / `توايلايت مودرن`) persisted in local preferences.
  - **Performance Polish:** Pair this pass with `ref.watch(...select(...))` scoping in `HomeScreen` and `RepaintBoundary` on `InteractionMoment` & `CelebrationBurst`.

---

## 10. Prioritized Remediation Roadmap

| Priority | Item | Effort | Impact |
|---|---|---|---|
| **P0** | Unify `StarryTokens.dark.sheetSurface` (`#463181` → `#102854`) | ~15 min | Fixes visual clash across all Dark bottom sheets (`06`, `07`, `08`, `11`) |
| **P0** | Replace 1-tap `اللغة` / `المظهر` toggles with picker bottom sheets | ~45 min | Prevents accidental language/theme switches |
| **P0** | Restyle `Delete Account` with destructive error tokens + `24dp` spacing | ~20 min | Prevents destructive mis-taps on Profile |
| **P1** | Fix clipped horizontal chips (`اختصارات سريعة`, `رسايل صغيرة`, Sweet Jar filters) | ~45 min | Eliminates cut-off labels and adds scroll clarity |
| **P1** | Remove duplicate greeting sun icon & localize `"Welcome"` in Envelope | ~20 min | Cleans top fold and fixes RTL immersion |
| **P1** | Add `6–8dp` vertical padding above widget labels (`21_widget_together_normal`) | ~20 min | Stops text from touching wooden desk edge |
| **P1** | Scope `HomeScreen` `ref.watch` calls with `.select()` + add `RepaintBoundary` | ~60 min | Cuts unnecessary full-screen rebuilds |
| **P2** | **Blueprint A:** Richer character illustrations on `/interaction_detail/:id` (`im_here`) | ~1–2 hr | Transforms sparse detail screen into emotional highlight |
| **P2** | **Blueprint B:** Add `can_call` (`تقدر ترن عليّ` / `تقدري ترني عليّ`) via `ADR-ENV-22` | ~2–3 hr | Balances 2×2 availability grid + adds high-value status |
| **P2** | **Blueprint C:** Add optional **Modern Twilight** theme preset | ~1.5 hr | Delivers sleek, unified obsidian-indigo glassmorphic option |
| **P3** | Replace remaining structural emojis (`🫂`, `💋`, `✨`) with cohesive vector icons | ~1 hr | Unifies icon stroke language across Android & iOS |

---

## 11. Design System & Token Governance Recommendations

1. **Keep `day10_design_system_test.dart` as the Gatekeeper:** Extend its `StarryTokens` contrast suite to cover `modernTwilight` and `canCall` automatically before any theme ships.
2. **Surface Family Rule:** Enforce in code review that `sheetSurface` and `glassSurfaceStrong` share the same hue angle (`±15°`) as `backdropTop`/`backdropBottom` in every theme preset.
3. **Iconography Standard:** Prohibit emojis inside `OutlinedButton` / `ChoiceChip` / `FilterChip` labels in favor of Material / custom SVG icons so layout metrics remain deterministic across OEMs.

---

## 12. Verification & QA Plan (Post-Approval)

Once you approve implementation (all or selected P0–P2 items / Blueprints A–C):
1. Run `flutter analyze --no-pub` and full `flutter test --no-pub` (including updated `day10_design_system_test.dart`).
2. If Blueprint B (`can_call`) is approved: draft `ADR-ENV-22`, update `docs/CONTRACTS.md`, and coordinate Supabase enum migration before Dart/Kotlin/Swift changes.
3. Rebuild Release APK and re-verify on `326b22a7` (`RMX2170`) and `emulator-5554` with fresh before/after screenshots, plus inspect Small/Medium Android widgets and Arabic RTL Profile screen.

---

## 13. Audit-First Sign-Off

This audit was conducted strictly in **read-only / inspection mode**. Zero lines of application code (`lib/**`, `android/**`, `ios/**`, `supabase/**`, `test/**`, `docs/**`, `pubspec.yaml`, `UIUX/**`) were modified, and no `git commit` or `git push` was run.

**Ready for your decision:** Please confirm which items (e.g., **All P0+P1 fixes + Blueprints A, B, and C**) you would like me to implement next.
