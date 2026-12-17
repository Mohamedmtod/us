# Day 17 — UI/UX Audit Polish, `can_call`, `Modern Twilight` & `together_im_here` (2026-12-16)

## Summary
Executed all P0–P3 findings from `reports/ui-ux-audit.md` alongside the three owner-approved enhancements (`ADR-ENV-22`):
1. **Supabase & Contracts (`ADR-ENV-22`):**
   - Added `supabase/migrations/20261216000100_adr_env_22_can_call_availability.sql` expanding `public.user_statuses.availability_id` CHECK to `('available', 'can_call', 'reply_later', 'do_not_disturb')`.
   - Pushed live to Production (`ustm`) via `npx supabase db push --remote --yes` (`PUSH_EXIT:0`, verified in `migration list --remote`).
   - Updated `docs/DECISIONS.md` and `docs/CONTRACTS.md` (§3, §6, §8, §12).
2. **V3 Gesture Scene (`together_im_here`):**
   - Generated `together_im_here`, verified identity/proportions/palette against the approved neutral Master Sheets, flood-filled to 512×512 transparent RGBA PNG (`assets/characters/source/gestures/together_im_here.png`), synced 30 scenes (`dart run tool/sync_character_assets.dart`), built Gate 0 garment masks (`Max skin/hair overlap: 0.35% <= 0.50%`), and copied Android widget masks to `android/app/src/main/assets/masks/`.
3. **Theme Tokens & `Modern Twilight`:**
   - Fixed `StarryTokens.dark.sheetSurface` (`#463181` → `#102854` `darkSheetNavy`) and unified `bottomSheetTheme`.
   - Added `AppThemePreset` (`dark`, `light`, `modernTwilight`) + `StarryTokens.modernTwilight` (`#061338 → #0D1B44` obsidian-indigo glassmorphic preset) + `canCall` tokens (`#4DD0A1` dark / `#147A58` light).
4. **Screen & Widget Polish:**
   - Replaced clipped horizontal chips in `QuickPresetsBar`, `LittleNotesSection`, and `SweetJarScreen` with `Wrap` + cohesive Material vector icons (`Icons.*`) instead of raster emojis.
   - Added balanced 2×2 `AvailabilityGridSelector` (`available`, `can_call`, `reply_later`, `do_not_disturb`) with gender-aware Arabic labels (`تقدري ترني عليّ` / `تقدر ترن عليّ`).
   - Elevated `together_sad` Lottie raincloud above character heads and wrapped `InteractionMomentStage`'s animated `Stack` in `RepaintBoundary`.
   - Enriched `InteractionDetailScreen` with `together_im_here` / `together_hug` / `together_kiss_*` / `together_sleeping` scenes + `"رد بالمثل 🤍"` CTA; localized `"Welcome"` seed in `WelcomeEnvelopeScreen` + added `together_im_here` art.
   - Added live HEX color preview swatch + `Semantics` preset labels in `OutfitColorSheet`.
   - Replaced 1-tap Language/Appearance toggles in `SettingsScreen` with scrollable modal picker sheets; styled `ProfileScreen` `Delete Account` with `errorSurface`/`errorText`/`errorBorder`, boosted `SegmentedButton` active contrast, and compacted `BirthDateCard` (safe at `1.6x`).
   - Updated Android widget (`BetweenUsWidgetHelper.kt`, `between_us_widget_{medium,small}.xml`) with `can_call` emerald dot, `together_im_here` animated moment, improved Together desk spacing, preserved Together Mode on pending requests, and larger `✕` target (`36dp`/`30dp`).
   - Updated `BetweenUsWidget.swift` with `can_call` color (`unverified` on Windows — no macOS/iPhone).

## Verification
- `flutter gen-l10n`: exit `0`.
- `flutter analyze --no-pub`: **0 issues** (`No issues found!`).
- `flutter test --no-pub`: **282 passed, 0 failed** (`~10` live integration tests skipped without `--dart-define-from-file=.env`).
- `flutter build apk --release --dart-define-from-file=.env`: built `71.0MB` (`BUILD_EXIT:0`), installed on `326b22a7` (`RMX2170`) & `emulator-5554`.
- Live two-device QA (`artifacts/ui-review-after/`, 11 screenshots inspected): verified Dark/Modern Twilight themes, unified `#102854` sheets, live `can_call` sync from emulator to `RMX2170` + widget `#4DD0A1` dot, Arabic RTL Profile, Welcome Envelope, `/interaction_detail/:id` `together_im_here`, and FCM-driven `together_im_here` widget moment.
- Minor observed visual note: on `1080×2400 @ 480dpi`, the selected `"تقدري ترني ع..."` chip inside the 2×2 grid slightly ellipsizes due to the active `ChoiceChip` checkmark; `showCheckmark: false` can be added in a future micro-tweak if desired.
