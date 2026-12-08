# HANDOFF.md — Agent Communication

**Last Updated:** Day 11 ready (`day-11-ready`, 2026-12-08)

---

## From Day 11 → Owner / Next Session

### Landed (details: `progress/day-11.md`, `docs/RELEASE_CHECKLIST.md`)
- **Interaction Request Lifecycle (ADR-ENV-15):** Migration `20261208000100_adr_env_15_interaction_requests.sql` applied to production (`ustm`, `fpebzeokqccvtftqxzrq`). `kiss` (`cheek`/`head`) and `hug` requests flow through `sent → accepted / rejected` (24h expiry, write-once `responded_at`, FIFO queue, best-effort `dispatchPush`, `InteractionRequestBanner`, `InteractionRequestStatusBanner`, `InteractionMomentStage`).
- **Home Widget Indicator (ADR-ENV-16):** `WidgetPayloadBuilder` emits 16 keys including `pending_request`; Android (`BetweenUsWidgetHelper.kt` + Small/Medium XML) and iOS (`BetweenUsWidget.swift`) show a subtle indicator only (tapping opens `/home`).
- **Art System (`ART_PROMPTS.md`):** Separated `IDENTITY_LOCK_*`, `OUTFIT_SHAPE_*`, and `PALETTE_LOCK` (`default-v1`), generated `*_master_sheet_neutral.jfif`, extended `tool/sync_character_assets.dart` for optional `gestures/` scenes.
- **Verification:** `flutter analyze` clean (0 issues), `231/231` unit/widget tests pass, `8/8` live Supabase tests pass, release APK (`61.5 MB`) built and launched on `emulator-5554`, live 2-device Realtime verified on `RMX2170` + `emulator-5554` (debug build).

### Next / Remaining
1. **Remaining 6/26 Art Scenes:** Resume `gemini-3.1-flash-image` after quota reset for the remaining 6 scenes (`girl_break_happy`, `girl_break_sad`, `girl_sleeping_calm`, `together_kiss_cheek`, `together_kiss_head`, `together_sad`) — 20 ready scenes are preserved in `build/.tmp/pilot/`, `build/.tmp/generated_512/`, `build/.tmp/generated_256/` — copy all 26 to `assets/characters/source/`, and run `dart run tool/sync_character_assets.dart`.
2. **Physical Device Checks:** Install release APK on `RMX2170` (was locked/`unauthorized` during release install), pin Android widgets on launcher to verify `pending_request` badge, and feel physical haptics/60fps.
3. **iOS:** Run `codemagic.yaml`, add WidgetKit target, wire `betweenus://`, sideload and verify on iPhone.
4. **Last Step:** Re-enable **Confirm email** in Supabase Auth and rebuild final release APK.
