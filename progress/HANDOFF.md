# HANDOFF.md — Agent Communication

**Last Updated:** Day 1 Complete

---

## From Day 1 → Day 2 (`flutter-agent`)

### Landed on Day 1
✓ Flutter project scaffolded (`between_us`, SDK 3.47.7 / Dart 3.13.5) with `pubspec.yaml`, `l10n.yaml`, Arabic/English ARB localization  
✓ 3 Supabase migrations applied to linked project `ustm` (`fpebzeokqccvtftqxzrq`):
  - `20261130000100_init_tables.sql` (all 8 tables, constraints, `birth_date` on `profiles`, Realtime publication)
  - `20261130000200_rls_policies.sql` (strict RLS on all 8 tables)
  - `20261130000300_secure_rpcs.sql` (`create_couple`, `generate_invite_code`, `redeem_invite_code`, `unpair_couple`, `delete_user_account`)  
✓ Auth (`LoginScreen`, `SignupScreen`, `SplashScreen`), Profile (`DisplayNameScreen` + optional `birth_date`, `CharacterSelectScreen`, `ProfileScreen`), Settings (`SettingsScreen`), Pairing (`PairingScreen`), `CharacterRenderer` placeholder skeleton (`boy_base.png`, `girl_base.png`)  
✓ Verification: `flutter analyze` clean, 11 unit/widget tests pass, 1 live Supabase anon RLS/RPC test passes, `flutter build apk --debug --dart-define-from-file=.env` passes (`app-debug.apk`).

### Important Notes & Honest Blockers for Day 2
- **Emulator disk blocker:** `Pixel_8_Edited_API_36` refused to boot because `C:` has only `0.47 GB` free. Do not claim UI/device verification until `C:` has space (or AVD moved to `E:`/`F:`) or a physical Android phone is connected via USB.
- **Email confirmation:** Supabase Cloud Auth currently has "Confirm email" enabled (`signUp` returns `session == null` until confirmed). `SignupScreen` handles this gracefully with `authEmailConfirmNotice`.
- **`user_statuses` contract:** Table is already migrated with `user_id`, `couple_id`, `activity_id`, `mood_id`, `availability_id`, `note`, `activity_expires_at`, `updated_at` and Realtime enabled. Never overwrite unrelated dimensions on partial updates!
- **Do NOT touch:** `supabase/migrations/` (owned by `backend-agent`).

---

## Day 2 Scope Reminder (`flutter-agent`)
- Build Home screen 3D status UI (6 Activities, 6 Moods, 3 Availabilities, 4 Quick Presets)
- Implement `userStatusProvider`, `partnerStatusProvider` (Realtime), partial updates, local lazy expiration (`activity_expires_at` → `relaxing`), and offline caching (`shared_preferences`)
- Write unit/widget tests for status dimension independence, lazy expiration, and offline fallback

---

**Hand off to: Day 2 `flutter-agent`**
