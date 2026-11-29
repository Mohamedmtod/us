# HANDOFF.md — Agent Communication

**Last Updated:** Pre-Day 1

---

## From Pre-Day Setup → Day 1

### Completed by Orchestrator
✓ All documentation (`CLAUDE.md`, `AGENTS.md`, `docs/*`, `docs/art/ART_PROMPTS.md`, `CONTRACTS.md`, `DECISIONS.md`)  
✓ Character master sheets (`docs/art/MOHAMMED_master_sheet.jfif`, `docs/art/TASBEEH_master_sheet.jfif`)  
✓ Project structure (directories, git init, GitHub remote `https://github.com/Mohamedmtod/us.git` on `main`)  
✓ `SETUP_GUIDE.md` verified against actual SDK versions; `flutter doctor` clean ("No issues found!")  
✓ `adb` added to User PATH (`F:\Android\Sdk\platform-tools`, v1.0.41) & Emulator AVD confirmed (`Pixel_8_Edited_API_36`)  
✓ `.gitignore` (secrets protected) + `.env` created locally by user (never read or committed)  

### Remaining / Optional Notes for Day 1 Start
- [ ] Verify `.env` Supabase URL + anon key work against live Supabase during Day 1 setup
- [ ] Physical Android device not connected yet (use `Pixel_8_Edited_API_36` emulator for initial setup; connect phone via USB for 2-device testing)
- [ ] Welcome envelope default message (non-blocking until Day 4; use a warm default for testing if not provided)

### Day 1 Agent Responsibilities

#### backend-agent
- **Scope:** Supabase migrations, RLS policies, secure RPCs
- **Deliverables:**
  - All 8 tables (profiles, couples, user_statuses, messages, interactions, sweet_jar_notes, notification_preferences, device_tokens)
  - RLS policies on every table
  - SECURITY DEFINER RPCs: create_couple, generate_invite_code, redeem_invite_code, unpair_couple, delete_user_account
  - `flutter pub get` works
  - Supabase connection verified from Flutter

#### flutter-agent
- **Scope:** Auth, Profile creation, Character selection, Couple pairing UI/flow
- **Deliverables:**
  - Supabase Auth integrated (no Firebase Auth; Firebase is FCM-only, Day 8)
  - Profile creation screen + display name input
  - Character selection (boy/girl radio buttons)
  - Couple pairing flow (create or join with invite code)
  - First-time user welcome screens
  - `flutter analyze` clean
  - Basic unit tests for auth logic

### Gate Verification (End of Day 1)
- [ ] Two independent accounts created via app
- [ ] Couple pairing works (Person A → invite code → Person B joins)
- [ ] RLS enforced: account B cannot read account A's data
- [ ] `flutter build apk --dart-define-from-file=.env` succeeds
- [ ] No hardcoded credentials in codebase

### Blockers to Report
- If Supabase creation fails: "Supabase blocked — [error details]"
- If Flutter create fails: "flutter create blocked — [error details]"
- If Android toolchain issues: "Android toolchain blocked — [error details]"

---

## Notes for Day 2 Agent (flutter-agent)
- Input from Day 1: auth system, database schema
- Do NOT modify Supabase migrations (backend owns that)
- Coordinate on Riverpod provider shapes before coding (see CONTRACTS.md)

---

## Notes for Day 3 Agent (native-widgets-agent)
- Day 2 must complete: status system + Realtime
- You'll build CharacterRenderer + asset sync
- Coordinate with backend on asset schema

---

## Handoff Checklist (Day 1 End)
- [ ] `progress/day-01.md` written with actual results
- [ ] `progress/STATUS.md` updated (Day 1 ✓, Day 2 → next agent)
- [ ] `git tag day-01-done` created
- [ ] No fabricated build/test results
- [ ] All blockers documented honestly

---

**Hand off to: Day 2 flutter-agent**
