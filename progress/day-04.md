# Day 4 Report — Core Communication & First-Open Surprise

**Date:** 2026-11-30  
**Agents Executed (Sequential):** Orchestrator → `backend-agent` → `flutter-agent` → `qa-agent`  
**Status:** ✅ Day 4 Complete (All 33 unit/widget tests + live Supabase E2E + Debug APK pass)

---

## 1. Scope Completed

### Contracts & Backend (`docs/DECISIONS.md`, `docs/CONTRACTS.md`, `supabase/migrations/`)
- Added `ADR-ENV-13` in `docs/DECISIONS.md` and updated `docs/CONTRACTS.md` (supporting `/welcome_envelope` route, `messagesProvider`, `mark_welcome_seen` RPC) while keeping all frozen IDs, 8 tables, and 15 widget keys untouched.
- Applied `supabase/migrations/20261130000500_day4_communication_and_guards.sql` to `ustm` (`fpebzeokqccvtftqxzrq`):
  - Enforced via `protect_couples_immutable_columns()` and `mark_welcome_seen(couple_id)` that ONLY `member_two` can set `member_two_welcome_seen_at`, and only once (replays never overwrite it).
  - Added 10-second rate-limit triggers on `messages` (per couple+sender) and `interactions` (per couple+sender+type) with clear error messages.
  - Verified `messages` and `interactions` in `supabase_realtime` publication.

### Flutter App (`flutter-agent`)
- **Models & Repositories:** `lib/data/models/message_model.dart` (`LittleNote`, max 200 chars), `lib/data/models/interaction_model.dart` (`CoupleInteraction`), `lib/data/repositories/messages_repository.dart`, `lib/data/repositories/interactions_repository.dart`, `CoupleRepository.markWelcomeSeen`.
- **Providers:** `lib/providers/messages_provider.dart` (Realtime), `lib/providers/interactions_provider.dart` (Realtime), `currentUserIdProvider` in `lib/providers/auth_provider.dart`.
- **UI & Flows:**
  - `lib/features/pairing/presentation/welcome_envelope_screen.dart` (`/welcome_envelope`, `/welcome_envelope?replay=1` in Settings, default `"وجودك هنا مخلّي كل حاجة أحلى 🤍"`).
  - `lib/features/messages/presentation/little_notes_section.dart` (200-char limit, 4 quick-pick suggestions, recent list with warm relative time, Realtime updates, rate-limit banner).
  - `lib/features/interactions/presentation/interactions_section.dart` & `interaction_detail_screen.dart` (6 interaction types, haptics, incoming banner with 1-tap `"ردّها 🤍"`, `viewed_at` tracking).

---

## 2. QA Report — Day 4

### Tests Run (After Final Code Edit, `TEMP`/`TMP` on `F:\dev\us\build\.tmp`)
- `flutter analyze`: **`No issues found! (ran in 5.8s)`**
- `flutter test test/unit test/widget_test.dart test/widget`: **33 passed, 0 failed** (incl. `day4_communication_test.dart` and `day4_communication_widget_test.dart`)
- `flutter test test/integration/day4_live_supabase_test.dart --dart-define-from-file=.env`: **1 passed, 0 failed** (verified `member_one` rejected by `mark_welcome_seen`, `member_two` sets once, 10s rate limits on `messages` & `interactions`, Realtime delivery, `viewed_at` update, reply back, cleanup)
- `flutter build apk --debug --dart-define-from-file=.env`: **Succeeded** (`√ Built build\app\outputs\flutter-apk\app-debug.apk`, 46.6s)
- `RMX2170` (`326b22a7`): `adb install -r` **Succeeded** (`am start` reported activity class check mismatch — inspecting manifest for Day 5 widget deep link).

### Unverified / Pending User Action
- Manual two-device visual walkthrough of Welcome Envelope, Little Notes, and Interactions on `RMX2170`.
- `iOS`: Unverified on Windows (pending Day 10).
