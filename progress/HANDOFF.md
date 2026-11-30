# HANDOFF.md — Agent Communication

**Last Updated:** Day 3 Complete

---

## From Day 3 → Day 4 (`flutter-agent`)

### Landed on Day 3
✓ `assets/characters/manifest.json` + `assets/characters/source/{boy,girl,together}/` (22 clean transparent placeholder PNGs matching `docs/art/ART_PROMPTS.md`)  
✓ `tool/sync_character_assets.dart` (filename & manifest validator + SHA-256 hashes + PNG resizer using `image` & `crypto` dev dependencies):
  - `512x512` PNGs → `assets/characters/rendered/` (22 files)
  - `256x256` PNGs → `ios/BetweenUsWidget/Assets.xcassets/{key}.imageset/` (22 sets + `Contents.json`)
  - `256x256` PNGs → `android/app/src/main/res/drawable-nodpi/` (22 drawables, verified in Gradle APK build)  
✓ `CharacterSceneResolver` (`lib/providers/character_scene_provider.dart`), `CharacterRenderer` + `TogetherCharacterRenderer` (`lib/features/characters/presentation/character_renderer.dart`), and `HomeScreen` integration with `manifest.json`, 3-tier fallback, and `together_{activity}` scenes.  
✓ Verification: `sync_character_assets --dry-run` (`22 scenes validated`), `flutter analyze` clean, 27 unit/widget tests pass, `app-debug.apk` built cleanly.

### Mandatory UI/UX & Host Constraints for Day 4 (`flutter-agent`)
- **UI/UX & Color Standard (`ui-ux-pro-max`):** All UI/UX components, color contrast (>=4.5:1), touch targets (>=48dp Android / >=44pt iOS), Light/Dark parity (`StarryBackdrop`, `Theme.of(context).colorScheme`), and accessibility (`Semantics`, `ExcludeSemantics`) MUST follow `.agents/skills/ui-ux-pro-max/SKILL.md` (`--stack flutter`, `--domain ux`, `--domain color`) alongside `CONTRACTS.md` Starry Twilight tokens.
- **Host disk space:** `C:` drive has limited free space (< 0.5 GB). Redirect `TEMP`/`TMP` to `F:\dev\us\build\.tmp` when running `flutter test` (and clean up afterward).
- **Do NOT touch:** `supabase/migrations/` (tables `messages`, `interactions`, and `couples.welcome_message`/`member_two_welcome_seen_at` + RLS + Realtime publication are already migrated from Day 1!) or `tool/sync_character_assets.dart` / `assets/characters/`.

---

## Day 4 Scope Reminder (`flutter-agent`)
- **First-Open Surprise:** Animated welcome envelope shown once when `member_two` enters after pairing (`couples.welcome_message`, updates `member_two_welcome_seen_at`), with replay option in Settings.
- **Little Notes (`messages`):** Send screen (max 200 chars, quick-pick suggestions), recent notes list (sender name, warm relative time), Realtime sync.
- **Predefined Interactions (`interactions`):** 6 types (`hug`, `kiss`, `cheer_up`, `im_here`, `thinking_of_you`, `good_night`), haptic feedback, 1-Tap "Send Back", and `viewed_at` tracking.

---

**Hand off to: Day 4 `flutter-agent`**
