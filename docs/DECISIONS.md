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

### ADR-ENV-14: Central Client Diagnostics (`app_error_logs` + `report_client_error`)
**Status:** Approved (Day 10, owner-requested). Adds one table and one RPC; no frozen enum, existing table, widget key, route or existing RPC signature changes (ADR-ENV-09: migration only).  
**Why:** Recoverable and unhandled client errors on real devices were invisible; the owner needs one place to diagnose them without an in-app viewer and without collecting personal content.  
**What:**
- Table `public.app_error_logs` (RLS enabled, **no** SELECT/UPDATE/DELETE policy; `anon`/`authenticated` have no table privileges). Readable only by the project owner via the Supabase dashboard / service role.
- Sole client write path: `report_client_error(...)`, `SECURITY DEFINER`, `SET search_path = public`, `EXECUTE` for `authenticated` only. It derives the user from `auth.uid()` (never a parameter), validates severity/source/field sizes, accepts only an allowlist of scalar `context` keys, and rate-limits per user (silent no-op when exceeded, so clients never loop).
- **Never stored:** passwords, auth/FCM tokens, e-mails, invite codes, Little Notes, Sweet Jar text, welcome messages, display names or any other user-entered text. The client sanitizes and truncates before sending; the RPC enforces limits again.
- Retention: 30 days. A versioned migration schedules a daily cleanup (`pg_cron` when the extension is available) and the RPC also purges expired rows opportunistically, so retention does not depend on cron availability.
- Client: injected `AppDiagnostics` service. Captures Flutter framework + platform-dispatcher errors and explicit repository/UI/bootstrap/auth/routing/push/widget-sync/lifecycle failures; sanitizes, truncates, de-duplicates; persists a capped local queue (50 events, 7-day TTL) while offline/pre-auth and flushes after a valid session and on resume. Logging failures never block or change the user-facing error flow.
**Zero-cost:** Free-tier Postgres only; no third-party crash service.

---

### ADR-ENV-15: Interaction Request Lifecycle (`public.interactions` extension)
**Status:** Approved (Day 11, owner-requested). Extends `public.interactions` with `status`, `responded_at`, and `variant` (nullable); keeps the 6-value `interaction_type` enum frozen.
**Why:** Character interactions (`kiss` with `cheek`/`head` variant, and `hug`) need a live Request → Accept/Reject → animated moment cycle without breaking the frozen 6-value enum across DB, Edge Function, l10n, and widget contracts.
**What:**
- **Request lifecycle:** Every `public.interactions` row has `status TEXT NOT NULL DEFAULT 'sent' CHECK (status IN ('sent','accepted','rejected'))` and `responded_at TIMESTAMPTZ NULL` (paired constraint: `sent` ↔ `responded_at IS NULL`, non-`sent` ↔ `responded_at IS NOT NULL`). Allowed transitions: `sent → accepted` and `sent → rejected` only.
- **Variant:** `variant TEXT NULL CHECK (variant IS NULL OR (interaction_type = 'kiss' AND variant IN ('cheek','head')))`. Ignored for non-`kiss` types.
- **RLS & Trigger:** Receiver-only UPDATE under RLS (`receiver_id = auth.uid()`). A `BEFORE UPDATE` trigger (`enforce_interaction_respond_only`) enforces immutable columns (`sender_id`, `receiver_id`, `couple_id`, `interaction_type`, `created_at`, `variant`), restricts responses to `kiss`/`hug`, enforces 24-hour expiry (`created_at < now() - interval '24 hours'` raises `P0001`), sets `responded_at := now()` write-once, and prevents changing `status` once set.
- **Final rejection:** `rejected` is final. The sender sees a gentle one-time banner (deduped via `InAppBannerDeduplicator`) and a brief pout animation; no auto-resend or re-prompting.
- **Expiry & Cleanup:** `sent` requests expire after 24 hours (client hides them; trigger rejects late responses). Daily `pg_cron` (when available) purges `status = 'sent' AND created_at < now() - interval '30 days'` (dead rows with no user text). `accepted`/`rejected` rows remain.
- **Widget indicator only:** `pending_request` (ADR-ENV-16) shows a subtle indicator only; no accept/reject buttons on the widget; tapping opens `/home`.

---

### ADR-ENV-16: Home Widget Pending Request Indicator (`pending_request`)
**Status:** Approved (Day 11, owner-requested). Adds a 16th key `pending_request` (`'' | 'kiss' | 'hug'`) to `CONTRACTS.md §6`.
**Why:** When an incoming interaction request (`kiss` or `hug`, `status = 'sent'`, `< 24h`) is waiting, the Home Screen widget should show a calm indicator without cluttering the widget or introducing widget-level accept/reject actions.
**What:**
- `WidgetPayloadBuilder` emits `'pending_request'` (`'kiss' | 'hug' | ''`) from `pendingIncomingRequestProvider`.
- Android (`BetweenUsWidgetHelper`) and iOS (`BetweenUsWidget.swift`, unverified on Windows) show a subtle indicator label/dot only when `pending_request` is non-empty; **no** accept/reject buttons on the widget.
- Tapping the widget opens `betweenus://home` → `/home`, where `InteractionRequestBanner` is ready.
- Syncs on app foreground/resume (background FCM widget sync is deferred/unverified).

---

### ADR-ENV-17: Smart Tier-2 Character Fallback & Static Widget Drawable Map
**Status:** Approved (Day 12, owner-requested). Updates `CONTRACTS.md §7` fallback order; keeps all 6 `activity_id` and 6 `mood_id` enums frozen.
**Why:** Rigid Tier-2 `{avatar}_{activity}_normal` lookup dropped 13/36 `(activity × mood)` combinations (`sleeping`, `break`, `relaxing` lack `*_normal` art) straight to `{avatar}_base`. Additionally, Android AAPT omitted non-referenced drawables from `resources.arsc` in Release APKs because `BetweenUsWidgetHelper.kt` used dynamic `getIdentifier()`.
**What:**
- Resolvers in Dart (`CharacterSceneResolver`), Android (`BetweenUsWidgetHelper.kt`), and iOS (`BetweenUsWidget.swift`, unverified on Windows) check `{avatar}_{activity}_{smartDefault}` (`sleeping → calm`, `break + upset → sad`, `break → happy`, `relaxing → happy`, others → `normal`), then legacy `_normal`, then `{avatar}_base`.
- `BetweenUsWidgetHelper.kt` maps all 22 core scenes via a compile-time `when (sceneKey)` block referencing `R.drawable.*` directly.

---

### ADR-ENV-18: Avatar-Aware Natural Egyptian L10n & Explicit Allowlist Guard
**Status:** Approved (Day 12, owner-requested). Extends `CONTRACTS.md §8` with 34 avatar-aware `*_girl` ARB twins (`208` keys total in strict AR/EN parity); keeps all DB enums frozen.
**Why:** Generic Arabic wording felt robotic, pre-avatar auth/onboarding/error copy defaulted to masculine addressing, and partial `_girl` coverage mixed masculine and feminine grammar on Tasbeeh's screens.
**What:**
- **Strict naming convention:** Base keys always represent the **Boy (`AvatarType.boy`)** subject/speaker; `_girl` suffix keys represent the **Girl (`AvatarType.girl`)** subject/speaker (zero `_boy` suffixes).
- **Scoped coverage (honest boundary):** Pre-avatar auth/onboarding/pairing strings, error strings (including neutralized `errorEmailNotConfirmed`, `errorInviteExpired`, `errorProfileFirst`), confirmation dialogs (`sweetJarDeleteConfirm`, `settingsUnpairConfirm`, `settingsDeleteConfirm`), `welcomeEnvelopeEnterSpace`, shared action buttons, and calm empty states (`notesEmpty`) are gender-neutral; **34 key post-avatar UI strings** with gendered addressing have explicit `_girl` twins wired across Home, Quick Presets, Notes, Interactions, Sweet Jar (`sweetJarInputHint_girl`), Settings, Welcome Envelope (`welcomeEnvelopeTapToOpen_girl`), and Native Widgets.
- **Automated Guards (honest scope):**
  - `day12_phase1_fixes_test.dart` enforces strict AR/EN parity (`208 == 208`), zero `_boy` suffixes, 34/34 `_girl` UI wiring in non-generated `lib/` files, and an **explicit neutral classification allowlist (`kReviewedNeutralArbKeys`, 140 keys)** so any newly added ARB key fails CI until human-reviewed into the neutral allowlist or paired with a `${key}_girl` twin (avoiding false confidence from an incomplete Arabic imperative regex).
  - `day12_girl_copy_widget_test.dart` renders live `HomeScreen`, `LittleNotesSection`, and `SweetJarScreen` widgets with `AvatarType.girl` in `Locale('ar')` to verify female-addressed and neutralized copy in the actual UI.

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
| ADR-ENV-14 | Central Client Diagnostics (`app_error_logs`, `report_client_error`) | ✓ | Approved & Active |
| ADR-ENV-15 | Interaction Request Lifecycle (`public.interactions` extension) | ✓ | Approved & Active |
| ADR-ENV-16 | Home Widget Pending Request Indicator (`pending_request`) | ✓ | Approved & Active |
| ADR-ENV-17 | Smart Tier-2 Character Fallback & Static Widget Drawable Map | ✓ | Approved & Active |
| ADR-ENV-18 | Avatar-Aware Natural Egyptian L10n & Explicit Allowlist Guard | ✓ | Approved & Active |

### Documentation Change Log (Non-ADR)
- **2026-12-08:** Restructured `docs/art/ART_PROMPTS.md` into `IDENTITY_LOCK_*` / `OUTFIT_SHAPE_*` / `PALETTE_LOCK` (`default-v1`), added neutral outfit reference sheets (`*_master_sheet_neutral.jfif`), dual Template + Generation-Ready modes for all 26 scenes (22 core + 4 gestures), and `CONSISTENCY_VALIDATION` pilot/atomic rules.

---

**Last Updated:** Day 12 (2026-12-10)
