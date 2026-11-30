# DECISIONS.md — Approved ADRs & Open Questions

---

## Current Approved Decisions (Frozen)

### ADR-ENV-01 & ADR-ENV-02: iOS Feasibility Spike (Parallel, Not Blocking)
**Status:** Approved  
**Scope:** Parallel exploration (Day 1-2 onwards, does not block Android development)  
**What:** Prove Codemagic Free Tier → Unsigned IPA → SideStore/AltStore → WidgetKit + App Groups  
**Honest Verification:**
- If Codemagic builds and SideStore side-loads successfully: "iOS Feasibility ✓ verified on [device]"
- If blocked (credentials pending, no Mac access, etc.): "iOS Feasibility blocked: [reason]" (never fake results)
- WidgetKit + App Groups: tested functionally on simulator or device; if unavailable, mark "unverified pending iPhone"

**Impact on Mohamed's Device:** 7-day re-sign cycle + Push conditional (may not receive APNs until Apple account setup). Tasbeeh's Android unaffected.

---

### ADR-ENV-03: Android/iOS Push Notification Separation
**Status:** Approved  
**Android:** FCM HTTP v1 + Supabase Edge Function (Service Account JSON stored in Supabase Secrets only)  
**iOS:** In-App Notifications + Local Notifications (Remote Push deferred until Apple credentials available)  
**Never:** Hardcode keys; always use `--dart-define-from-file=.env` for local dev, Supabase Secrets for Edge Function.

---

### ADR-ENV-04: Environment Lock (10-Day Freeze)
**Status:** Approved  
**Frozen Versions:**
- Flutter: `3.47.7`
- Dart: `3.13.5`
- Android SDK: `36`

**Rule:** No `flutter upgrade` or SDK updates during the 10-day cycle. Run `flutter doctor` daily; report any `!` warnings.

---

### ADR-ENV-05: Single Orchestrator Ownership
**Status:** Approved  
**Orchestrator Owns:** `git` commits/tags/merges, `CLAUDE.md`, `AGENTS.md`, `docs/CONTRACTS.md`, `docs/DECISIONS.md`, `progress/STATUS.md`, `progress/HANDOFF.md`  
**Subagents:** Propose changes via new ADRs in this file; Orchestrator applies them before coding.  
**Sequential Execution:** One day, one agent. No parallel edits to same working tree.

---

### ADR-ENV-06: Secrets Audit & .gitignore
**Status:** Approved  
**In .gitignore (NEVER commit):**
- `.env` (local secrets)
- `*.jks`, `*.keystore` (Android signing keys)
- `*.p8` (iOS signing keys)
- `service-account*.json` (Firebase/Supabase keys)
- `secrets/` (directory)
- `art-source/` (original character art source files)
- Character art source files (Mohamed/Tasbeeh originals)

**Rule:** Always run `git status` before commit. Supabase Secrets (dashboard): store Service Account JSON for FCM.

---

### ADR-ENV-07: hide_activity Redaction (Real Data, Not UI-Only)
**Status:** Approved  
**What:** When a user enables `hide_activity`, the partner's queries return `activity_id = 'relaxing'` and `activity_expires_at = NULL` (real data mutation, not just UI hiding).  
**RLS:** Enforce at database level via policy, not Dart-level filtering.

---

### ADR-ENV-08: Widget Expiration & Scheduling
**Status:** Approved  
**iOS Widget:** Use Timeline API; compute `effective_activity` when updating timeline entries.  
**Android Widget:** Schedule updates at `activity_expires_at` via `WorkManager` or native scheduling; fall back to periodic refresh.  
**Both:** If `activity_expires_at != null && now > activity_expires_at`, display `relaxing`.

---

### ADR-ENV-09: DB Safety (Migrations Only)
**Status:** Approved  
**Rule:** No manual SQL edits in Supabase Cloud dashboard during development. All changes via versioned `supabase/migrations/`.  
**Never:** `DROP TABLE`, `TRUNCATE`, or `db reset` outside of migrations.

---

### ADR-ENV-10: Zero-Cost / No Credit Card (Enforcement)
**Status:** Approved  
**Supabase:** Free Tier (Edge Functions included)  
**Firebase:** Spark Plan (mutable to Blaze = auto-reject)  
**Android:** Direct APK, no Play Store  
**iOS:** Codemagic Free (Unsigned IPA), free Apple ID, SideStore/AltStore  
**Enforcement:** Any PR/commit proposing paid services = auto-revert.

---

### ADR-ENV-11: Device Reality & Test Priority
**Status:** Approved  
**Tasbeeh:** Android only → top priority: APK + AppWidget + stable FCM  
**Mohamed:** iOS primary + old Android → Realtime/Widget/Push from two accounts, iOS Feasibility parallel  
**Testing Strategy:** Early integration on real devices; Emulator for setup only.

---

### ADR-ENV-12: .env & Dart Defines (CLI Flag, Not pubspec.yaml)
**Status:** Approved  
**Usage:** `flutter run --dart-define-from-file=.env` and `flutter build apk/ipa --dart-define-from-file=.env`  
**NOT in pubspec.yaml:** Avoid hardcoding or asset inclusion.  
**Local Dev:** `.env` in repo root (in .gitignore).

---

### ADR-ENV-13: Supporting Routes, L10n Keys, Providers & DB Helpers (Days 4–7)
**Status:** Approved  
**Scope:** Days 4–7 implementation support without altering any frozen enum IDs, 8 table schemas, 15 widget payload keys, or the 5 core couple/account RPC signatures.  
**Additions:**
- **Supporting Routes:** `/welcome_envelope` (with `replay` query parameter) for the First-Open Surprise flow.
- **Supporting L10n Keys:** Communication, Welcome Envelope, Sweet Jar, Sync Magic, and Settings replay/toggle strings under `app_messages_*.arb`.
- **Supporting Providers:** `messagesProvider`, `welcomeEnvelopeSeenProvider`, `togetherModeEnabledProvider`, `widgetSyncProvider`, and `dayNightAmbienceProvider`.
- **Supporting DB RPCs:** `mark_welcome_seen(couple_id UUID)`, `get_partner_status()`, and `upsert_my_status(...)` (`SECURITY DEFINER SET search_path = public`), plus 10-second rate-limit triggers on `messages` and `interactions`.

---

## Open Questions (Needs User Input)

### Character Art Details
- [x] Mohamed: hair style/color, facial features, outfit, body type details? (`docs/art/ART_PROMPTS.md` + `MOHAMMED_master_sheet.jfif`)
- [x] Tasbeeh: hair style/color (hijab?), facial features, outfit, body type details? (`docs/art/ART_PROMPTS.md` + `TASBEEH_master_sheet.jfif`)
- [ ] Welcome envelope first message: what should the default text be for testing?
- [x] Any specific pastel colors or art style tweaks to "Starry Twilight"? (Locked in `docs/art/ART_PROMPTS.md` + master sheets)

### Supabase Project Details
- [x] Ready to create/have Supabase project? URL + anon key inserted into `.env` (gitignored)
- [ ] PostgreSQL locale preference (UTF-8 for Arabic support — default on Supabase, verify on Day 1)

### GitHub Private Repo
- [x] Creating before Day 1 or after environment setup? (`https://github.com/Mohamedmtod/us.git` private repo created & linked)
- [x] GitHub org or personal account? (Personal account `Mohamedmtod`)

### iOS Credentials (Day 10)
- [ ] Apple ID ready (free tier)?
- [ ] Codemagic account? SideStore/AltStore for sideloading?

### Firebase (Day 8)
- [ ] Spark Plan project ready? Service Account JSON?

---

## ADR Change Log

| ADR | Title | Approved | Status |
|---|---|---|---|
| ADR-ENV-01 | iOS Feasibility Spike | ✓ | Approved & Active |
| ADR-ENV-02 | iOS Feasibility Spike (cont.) | ✓ | Approved & Active |
| ADR-ENV-03 | Android/iOS Push Separation | ✓ | Approved & Active |
| ADR-ENV-04 | Environment Lock | ✓ | Approved & Active |
| ADR-ENV-05 | Single Orchestrator | ✓ | Approved & Active |
| ADR-ENV-06 | Secrets Audit | ✓ | Approved & Active |
| ADR-ENV-07 | hide_activity Redaction | ✓ | Approved & Active |
| ADR-ENV-08 | Widget Expiration | ✓ | Approved & Active |
| ADR-ENV-09 | DB Safety | ✓ | Approved & Active |
| ADR-ENV-10 | Zero-Cost Enforcement | ✓ | Approved & Active |
| ADR-ENV-11 | Device Reality | ✓ | Approved & Active |
| ADR-ENV-12 | .env & Dart Defines | ✓ | Approved & Active |
| ADR-ENV-13 | Supporting Routes, L10n, Providers & DB Helpers (Days 4–7) | ✓ | Approved & Active |

---

**Last Updated:** Pre-Day 1
