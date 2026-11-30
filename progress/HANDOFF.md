# HANDOFF.md — Agent Communication

**Last Updated:** Day 2 Complete

---

## From Day 2 → Day 3 (`native-widgets-agent`)

### Landed on Day 2
✓ Day 1 live 2-account pairing E2E verified (`create_couple`, `redeem_invite_code`, 3rd-member & RLS rejection, cleanup)  
✓ Backend migration `20261130000400_adr_env_07_hide_activity_redaction.sql` applied to `ustm`:
  - `user_statuses` SELECT RLS hides rows when partner has `hide_activity = true`
  - `get_partner_status()` returns DB-redacted `'relaxing'` + `NULL` expiry while preserving `mood_id` & `availability_id`
  - `upsert_my_status(...)` performs atomic partial updates across the 3 independent dimensions
  - `profiles` added to `supabase_realtime` publication  
✓ Flutter Day 2 Core:
  - `UserStatus` (`lib/data/models/status_model.dart`) + `ExpirationHelper` + `TimestampFormatter` + `QuickPresetId`
  - `LocalStatusStorage` (`shared_preferences` offline cache + pending sync queue)
  - `StatusRepository`, `userStatusProvider`, `partnerStatusProvider` (Realtime + `get_partner_status()`), `characterSceneProvider`
  - `HomeScreen` 3D independent selectors (6 activities, 6 moods, 3 availabilities), 4 Quick Presets, `AvailabilityBadge`, 1-min lazy expiration ticker, lifecycle reconnect sync, offline banner  
✓ Verification: `flutter analyze` clean, 18 unit/widget tests pass, 3 live Supabase tests pass (incl. Realtime & ADR-ENV-07), `app-debug.apk` built & installed on `RMX2170`.

### Notes & Constraints for Day 3 (`native-widgets-agent`)
- **UI/UX & Color Standard (`ui-ux-pro-max`):** All UI/UX components, color contrast (>=4.5:1), touch targets (>=48dp Android / >=44pt iOS), Light/Dark parity, and accessibility (`Semantics`, `ExcludeSemantics`) must follow `.agents/skills/ui-ux-pro-max/SKILL.md` (`--stack flutter`, `--stack swiftui`, `--domain ux`, `--domain color`) alongside `CONTRACTS.md` Starry Twilight tokens (`AppColors`, `StarryBackdrop`).
- **Host disk space:** `C:` drive has `0.37 GB` free. If `flutter test` fails with `errno = 112` on `C:\...\Temp`, run commands with `$env:TEMP = "F:\dev\us\build\.tmp"; $env:TMP = "F:\dev\us\build\.tmp"` (and clean up afterward).
- **UI/UX & Colors Standard:** Always consult `.agents/skills/ui-ux-pro-max/SKILL.md` (`--stack flutter` / `--stack swiftui` / `--domain ux`) alongside `docs/CONTRACTS.md` Starry Twilight palette for all upcoming UI & widget work.
- **CharacterRenderer & Resolver already stubbed cleanly:**
  - `lib/providers/character_scene_provider.dart` (`CharacterSceneResolver`) implements Tier 1 `{avatar}_{activity}_{mood}.png`, Tier 2 `{avatar}_{activity}_normal.png`, Tier 3 `{avatar}_base.png`.
  - `lib/features/characters/presentation/character_renderer.dart` loads `AssetManifest` and resolves with fallback to `boy_base.png` / `girl_base.png` placeholders.
- **Do NOT touch:** `supabase/migrations/` or Dart business logic (`lib/features/home/`, `lib/providers/user_status_provider.dart`, etc.).

---

## Day 3 Scope Reminder (`native-widgets-agent`)
- Create `assets/characters/source/{boy,girl,together}/` placeholders and `assets/characters/manifest.json`
- Build `tool/sync_character_assets.dart` validating filenames against `manifest.json` and exporting:
  - `512x512` PNGs → `assets/characters/rendered/`
  - `256x256` PNGs → `ios/BetweenUsWidget/Assets.xcassets/`
  - `256x256` PNGs → `android/app/src/main/res/drawable-nodpi/`
- Verify `CharacterRenderer` handles all activity/mood combinations via the 3-tier fallback chain with zero broken images.

---

**Hand off to: Day 3 `native-widgets-agent`**
