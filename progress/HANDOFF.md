# HANDOFF.md — Agent Communication

**Last Updated:** Day 2 Complete

---

## From Day 2 → Day 3 (`native-widgets-agent`)

### Landed on Day 2
✓ Day 1 live 2-account E2E test completed and passing against Supabase Cloud (`day1_live_supabase_test.dart`: 2/2 passed)  
✓ Backend migration `20261130000400_adr_env_07_hide_activity_redaction.sql` applied to `ustm`:
  - `user_statuses` SELECT RLS hides raw partner status when `profiles.hide_activity = true`
  - `get_partner_status()` RPC returns DB-redacted `'relaxing'` + `NULL` expiry while preserving `mood_id` & `availability_id`
  - `upsert_my_status(...)` RPC performs atomic 3D partial updates without overwriting omitted dimensions
  - `profiles` added to `supabase_realtime` publication  
✓ Day 2 Flutter features implemented:
  - `UserStatus` model + `ExpirationHelper` (computed lazy expiration offline & online) + `TimestampFormatter` (warm relative times + >6h stale indicator)
  - 4 Quick Presets (`QuickPresetId`), 3 independent chip selectors (`ActivityId`, `MoodId`, `AvailabilityId`), `AvailabilityBadge` separate pill
  - `LocalStatusStorage` (`shared_preferences` offline cache + pending sync queue) + `UserStatusNotifier` + `partnerStatusProvider` (Realtime stream)
✓ Verification: `flutter analyze` clean (0 issues), 18/18 unit/widget tests pass, 3/3 live Supabase E2E tests pass, `app-debug.apk` built and launched on `RMX2170` (`PID=10654`).

### Notes for Day 3 (`native-widgets-agent`)
- `CharacterRenderer` currently lives at `lib/features/characters/presentation/character_renderer.dart` and uses `CharacterSceneResolver` (`lib/providers/character_scene_provider.dart`) with `assets/characters/rendered/boy_base.png` and `girl_base.png`.
- Keep all `CONTRACTS.md` section 7 naming conventions (`{avatar}_{activity}_{mood}.png`, `{avatar}_{activity}_normal.png`, `{avatar}_base.png`, `together_{activity}.png`).
- Do **NOT** modify `supabase/migrations/` or Dart status/business logic in `lib/providers/user_status_provider.dart` / `partner_status_provider.dart`.
- Host note: if running `flutter test` on Windows, redirect `TEMP`/`TMP` to `F:` if `C:` disk space is low.

---

## Day 3 Scope Reminder (`native-widgets-agent`)
- Build `assets/characters/manifest.json` and `assets/characters/source/` (`boy/`, `girl/`, `together/`) with clean placeholders
- Build `tool/sync_character_assets.dart` validating against `manifest.json` and exporting:
  - `512x512` → `assets/characters/rendered/`
  - `256x256` → `ios/BetweenUsWidget/Assets.xcassets/`
  - `256x256` → `android/app/src/main/res/drawable-nodpi/`
- Verify `CharacterRenderer` handles every Activity × Mood combination via the 3-tier fallback without broken images

---

**Hand off to: Day 3 `native-widgets-agent`**
