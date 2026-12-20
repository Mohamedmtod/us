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

## ADR-ENV-19: First-Person Personalization, Extended Activities, Multi-Piece Outfit Colors, Slow Moments, Speech-Bubble Widget & Warm Push Copy
**Date:** Day 14 (2026-12-11) · **Status:** Approved by Owner · **Replaces/Extends:** ADR-ENV-03, ADR-ENV-15, ADR-ENV-16, ADR-ENV-18

**Why:**
Live two-device QA (`RMX2170` + `emulator-5554`) and owner UX review revealed five high-impact personalization gaps:
1. Third-person Arabic copy felt like an outside observer rather than Mohamed talking directly to Tasbeeh / "us", and `preset_free_label` used `فاضيلك`/`فاضيالك` instead of `فاضي`/`فاضية`.
2. Real-life work/study routines lacked dedicated scenes & selectors: Mohamed works in a perfume shop (`at_work`) or coding (`coding`), while Tasbeeh is at university (`at_work`), coding (`coding`), writing homework (`homework`), or homemaking (`working`).
3. Interaction moments (`1.2s`) were too fast for hugs/kisses and lacked an instant skip button; app-wide animations needed richer ambient motion.
4. Multi-piece garment color customization (`#RRGGBB` presets + open HEX input synced between partners) lacked masked rendering and automated face/skin bleed proof (`Gate 0`).
5. Push notifications (`push-dispatch`) and Home Widgets felt plain compared to the in-app experience (needed warm first-person notifications and a canvas-rendered widget with a sender speech bubble, rounded Arabic display typography, and synced outfit colors).

**What:**
- **Schema Extension (`20261211000100_adr_env_19_personalization.sql`):**
  - Expand `public.user_statuses.activity_id` CHECK to include `'coding'` and `'homework'`, with role-filtered activity chips in the UI (`ActivityId.forAvatar`).
  - Add 3 nullable hex columns on `public.profiles`: `outfit_color_hex`, `outfit_secondary_hex`, `outfit_tertiary_hex` (strict `^#[0-9A-Fa-f]{6}$` check) so Boy (Hoodie, Pants) and Girl (Hijab, Top, Skirt) recolor independently and sync live.
- **Zero-Bleed Outfit Masks (`Gate 0`):** Precomputed per-garment masks in `assets/characters/masks/` filtered by HSL + explicit skin/hair exclusion + connected components (`< 0.5%` face/skin/hair bleed threshold verified via contact sheet), applied runtime via `OutfitRecolorService` and shared into Android native widget assets.
- **Interaction & App Motion:** `accept` moment duration extended to `11.2s` (`reject` `3.2s`, `request` `2.4s`) with an instant `تخطي` (`Skip`) button; MotionPolicy-safe ambient sky, heartbeat sync connector, Lottie FX (`sparkles.json`, `cloud` on `upset`), feedback bursts, and Hero speech bubble.
- **Warm First-Person Push (`push-dispatch`) & Rich Widget:** Lock-screen-safe warm Egyptian notifications (`سيبتلك كلمة حلوة.. افتحي شوفيها 💌` / `عايز حضن منك دلوقتي 🫂🤍` etc.) with sender `display_name` + `subtype`; Android widget renders a sharp `RemoteViews` Canvas bitmap with rounded Arabic font, speech bubble beside the note sender's head (auto-hides after 6h), and synced garment colors (`25` widget payload keys).

---

## ADR-ENV-20: Interactive Animated Home-Screen Widget (Accept/Decline Actions, ViewFlipper Gesture Animations & Background FCM Widget Sync)
**Date:** Day 15 (2026-12-12) · **Status:** Approved & Implemented · **Extends:** ADR-ENV-08, ADR-ENV-15, ADR-ENV-16, ADR-ENV-19

**Why:**
After deploying Day 14, incoming hugs/kisses, declines, and warm interactions (`cheer_up` / `im_here` / `thinking_of_you` / `good_night`) only rendered a static text pill on the Android widget and only updated while the app was open — leaving the home-screen widget un-interactive when a partner was outside the app and without visual animation inside the widget itself.

**What:**
- **Additive Widget Payload Extension (`CONTRACTS.md` §6, `25 → 31` keys, zero DB schema changes):**
  - `pending_request_id` (UUID or `''`), `pending_request_variant` (`'cheek' | 'head' | ''`)
  - `active_moment_type` (`'hug' | 'kiss' | 'cheer_up' | 'im_here' | 'thinking_of_you' | 'good_night' | ''`), `active_moment_variant` (`'cheek' | 'head' | ''`), `active_moment_status` (`'accepted' | 'rejected' | 'sent' | ''`), `active_moment_expires_at` (ISO-8601 UTC string, 3-minute TTL, or `''`).
- **Interactive Widget Actions (`BetweenUsWidgetActionReceiver` + `home_widget` background worker):**
  - Pending incoming `hug`/`kiss` requests reveal **Accept (`قبول 🤍`)** and **Decline (`مش دلوقتي`)** buttons directly inside the Android launcher widget (`between_us_widget_{small,medium}.xml`).
  - Tapping Accept/Decline updates SharedPreferences immediately (0ms visual transition) and dispatches `HomeWidgetBackgroundWorker` → `widgetInteractivityCallback` (`betweenus://widget_respond?...`) to persist `respondToInteraction` in Supabase and trigger `push-dispatch`. Tapping `✕` dismisses an active moment cleanly.
- **3-Frame Animated `<ViewFlipper>` Moments Inside Android Widget:**
  - `between_us_widget_{small,medium}.xml` embed a 3-frame `<ViewFlipper>` (`flipInterval="520"`), with `between_us_widget_*` frame bitmaps capped `<= 240 KB/frame` (`<= 720 KB` total < Android 1MB Binder limit).
  - Accepted `hug`/`kiss` animate recolored `together_hug` / `together_kiss_cheek` / `together_kiss_head` gestures; declined requests animate recolored `together_sad`; warm interactions (`cheer_up` فرفش, `im_here`, `thinking_of_you`, `good_night`) animate both recolored characters with warm particle overlays.
- **Background FCM Widget Sync (`push-dispatch` v6 + `FirebaseMessaging.onBackgroundMessage`):**
  - `push-dispatch` fixes `case "rejected":` alongside `"declined"` and forwards non-PII `interaction_id`, `interaction_type`, `variant`, `status`, `subtype` in `message.data` so Android wakes the widget live even when the app is backgrounded/closed on the launcher.

---

## ADR-ENV-21: UI/UX Audit Polish, Gender-Aware Interactions, Opaque Sheets & Widget Parity (Day 16)
- **Context:** A 34-screenshot full-app & widget audit (`UIUX/`) surfaced 13 P0/P1/P2 findings: incomplete recolor masks on `together_studying` sleeves & `together_hug` hijab tail; masculine interaction/jar/banner labels shown to the wrong partner (`فرفش`/`بفكر فيك`/`تصبح على خير`/`بعتلك`/`لما توحشني`); translucent bottom sheets bleeding background text; unlabeled Outfit Customizer sliders & invisible dark swatch checkmarks; Light-mode black chip borders & mismatched FAB/button contrast; redundant hero heart circle & static night greeting icon; unstyled destructive actions; and non-RTL widget buttons / bitmap-drawn pending pills / missing widget Together Mode.
- **Decision (Zero DB Schema Changes):**
  - Extend `CONTRACTS.md §8` with `_girl` twins for `interaction_cheer_up`, `interaction_thinking_of_you`, `interaction_good_night`, `interactionsIncomingTitle`, `sweetJarCategoryMissMe`, `kissVariantSheetTitle`, plus neutral keys `outfitSliderHue`, `outfitSliderLightness`, `outfitResetShort`, and polish `statusAvailabilityTitle`, `notificationsChannelAndroid`, and `settingsTogetherMode`.
  - Expand `tool/build_outfit_masks.dart` bands for `together_studying` sleeves and `together_hug` hijab tail while preserving Gate 0 (`<= 0.50%` bleed).
  - Add opaque `sheetSurface`, soft Light-mode `chipTheme`, unified `floatingActionButtonTheme`, and luminance-aware swatch checkmarks in `lib/core/theme/`.
  - Enforce `android:layoutDirection="rtl"` on `widget_request_actions`, move pending request badges to native `widget_moment_badge` with semantic teal/slate backgrounds, and render `together_{activity}` scenes in Android widgets when both partners share an activity.

---

## ADR-ENV-22: Audit-Driven UI/UX Polish, `can_call` Availability, `Modern Twilight` Theme & `together_im_here` Art (Day 17)
**Date:** Day 17 (2026-12-16) · **Status:** Approved by Owner · **Extends:** ADR-ENV-17, ADR-ENV-18, ADR-ENV-20, ADR-ENV-21

**Why:**
A 26-screenshot AUDIT-FIRST inspection (`reports/ui-ux-audit.md`) across `RMX2170`, `emulator-5554`, Dark/Light modes, and Android Launcher widgets surfaced P0–P3 craft gaps alongside three owner-approved enhancements:
1. `StarryTokens.dark.sheetSurface` (`#463181`) clashed visually with the `#082674 → #0F4456` Dark-mode backdrop; Language/Appearance rows toggled on 1-tap without pickers; `Delete Account` lacked destructive styling.
2. Horizontal chip strips clipped mid-word; greeting headers showed duplicate sun/moon icons; structural emojis mixed with vector icons; `together_sad` Lottie raincloud overlapped faces; `/interaction_detail/:id` (`أنا هنا جنبك`) and `WelcomeEnvelopeScreen` felt sparse; `HomeScreen` watched 16 providers at root; Android widget Together labels touched the desk edge.
3. Owner requested: (A) dedicated comforting `together_im_here` V3 illustration, (B) 4th availability state `can_call` (`تقدري ترني عليّ` / `تقدر ترن عليّ`) in a balanced 2×2 grid, and (C) optional sleek `Modern Twilight` theme preset.

**What:**
- **Schema Extension (`20261216000100_adr_env_22_can_call_availability.sql`):** Expand `public.user_statuses.availability_id` CHECK to `('available', 'can_call', 'reply_later', 'do_not_disturb')`.
- **Theme & Tokens:** Unify `StarryTokens.dark.sheetSurface` (`#102854`), add `StarryTokens.modernTwilight` (`#061338 → #0D1B44` obsidian-indigo glassmorphic preset), and add `canCall` semantic colors (`#4DD0A1` dark / `#147A58` light).
- **V3 Gesture Art (`together_im_here`):** Add transparent 512×512 / 256×256 scene + Gate 0 garment masks + `InteractionDetailScreen` (`رد بالمثل 🤍`) + `WelcomeEnvelopeScreen` localization/art + widget `together_im_here` support.
- **Widget & Performance:** Lift Android Together scene & add desk spacing, preserve Together Mode during pending requests, expand `✕` target, and scope `HomeScreen` rebuilds with `.select()` + `RepaintBoundary`.

---

## ADR-ENV-23: Directional Kiss Scenes & `active_moment_requester` Widget Key
**Date:** 2026-12-16 · **Status:** Approved by Owner · **Extends:** ADR-ENV-20, ADR-ENV-22

**Why:**
Existing kiss gesture scenes (`together_kiss_cheek`, `together_kiss_head`) only depicted Boy kissing Girl. Owner rule **«اللي بيطلب هو اللي بيتباس»** ("whoever requests the kiss gets kissed") requires Girl kissing Boy when Boy is the requester.

**What:**
- **New Gesture Scenes (32 total = 25 Core + 7 Gestures):** Added 512×512 / 256×256 transparent RGBA scenes `together_kiss_cheek_girl` and `together_kiss_head_girl` plus Gate 0 garment masks (`max overlap 0.35%`).
- **Direction Resolution (`CharacterSceneResolver.gestureNameForMoment`):** Accepts `AvatarType? requesterAvatar`; when `requesterAvatar == AvatarType.boy`, returns `${base}_girl` (`together_kiss_cheek_girl` / `together_kiss_head_girl`); when `requesterAvatar == AvatarType.girl`, returns `base` (`together_kiss_cheek` / `together_kiss_head`).
- **32nd Widget Contract Key (`active_moment_requester`):** Added `'boy' | 'girl' | ''` to `WidgetPayloadBuilder`, `applyFcmDataToWidget`, `BetweenUsWidgetActionReceiver`, and `BetweenUsWidgetHelper` (`girlKissesBoy = snapshot.activeMomentRequester == "boy"`).
- **Platform Status:** Android widget & in-app screens verified live on `RMX2170` + `emulator-5554`; iOS `BetweenUsWidget.swift` parity remains **unverified** (no macOS/iPhone).

---

## ADR-ENV-24: Lifestyle Art Upgrades, Customizable Quick Little Notes & Action-Specific Verb CTAs
**Date:** 2026-12-16 · **Status:** Approved by Owner · **Extends:** ADR-ENV-18, ADR-ENV-19, ADR-ENV-22

**Why:**
Owner reviewed live lifestyle accuracy and communication flows and requested:
1. Refreshing three lifestyle scenes to match real daily routines: `boy_at_work_normal` (authentic perfume shop counter with minimalist glass bottles, no bow), `boy_relaxing_happy` (sitting relaxed on bed during free time), and `girl_relaxing_happy` (watching a movie on laptop instead of reading a book).
2. Letting either partner customize Quick Little Notes (`+` manager sheet to add without a hard cap, edit/replace any preset such as «اشرب مية», delete, or reset to defaults, persisted locally in `SharedPreferences`).
3. Replacing generic «بالمثل» / «رد بالمثل» reply CTAs with action-specific, gender-aware verb CTAs (e.g., `احضنها 🤍` / `احضنيه 🤍`, `بوسها 🤍` / `بوسيه 🤍`, `بوس راسها 🤍` / `بوسي راسه 🤍`, `فرفشها 🤍` / `فرفشيه 🤍`).

**What:**
- **Art Refresh (`docs/art/ART_PROMPTS.md` + Gate 0 masks):** Updated `boy_at_work_normal.png`, `boy_relaxing_happy.png`, and `girl_relaxing_happy.png` (still 32 synced scenes) and regenerated per-garment masks.
- **Quick Notes Persistence (`lib/providers/quick_notes_provider.dart`):** Added `QuickNotesNotifier` (`custom_quick_notes_v1` in `SharedPreferences`) and `+` manager bottom sheet + long-press edit dialog in `LittleNotesSection`.
- **Action-Specific CTAs (`interactions_section.dart`, `interaction_detail_screen.dart`):** Added `localizedInteractionActionCta(...)` backed by 14 new ARB keys, keeping legacy `button_reply_back` / `interactionSendBack` keys intact.

---

## ADR-ENV-25: Full 32-Scene Mask Completeness, Android HSL Parity & RTL-Aligned Integrated Outfit Sliders
**Date:** 2026-12-17 · **Status:** Approved by Owner · **Extends:** ADR-ENV-19, ADR-ENV-21

**Why:**
A full 32-scene pixel audit of `assets/characters/masks/` and `OutfitColorSheet` surfaced partial-coloring bugs (hardcoded `together_*` waist-up lists omitting `together_im_here` / `together_kiss_*_girl`, `together_sad` split slicing the boy's right sleeve, `girl_relaxing_happy` left sleeve cutoff, `girl_at_work_normal` missing skirt, `boy_at_work_normal` false-positive pants mask on perfume bottles, floating hearts in `girl_hijab`, and Flutter/Android mask hash drift), HSV vs HSL divergence on the Android widget, and detached, confusing `Slider` tracks in Arabic RTL.

**What:**
- **Mask Completeness (`tool/build_outfit_masks.dart`):** Replaced hardcoded `together_*` lists with `(isTogether && !isSleeping)`, fixed `together_sad` split (`0.54`), widened `girl_relaxing_happy` sweater band (`nx >= 0.13`), enabled `girl_at_work_normal` skirt (`ny >= 0.83`), suppressed `boy_at_work_normal` pants, added `_dropFloatingHijabProps`, added `_growAndFillBoyHoodie`/`_growAndFillBoyPants`/`_growAndFillGirlSkirt`, enforced mutual exclusivity across garments, and mirrored all 89 masks to `android/app/src/main/assets/masks/`.
- **Android Widget HSL Parity (`BetweenUsWidgetHelper.kt`):** Replaced HSV recoloring with luminance-preserving HSL (`rgbToHsl` / `hslToRgb`) matching Flutter's `recolorRawRgbaBytes`.
- **Integrated RTL/LTR Gradient Sliders (`outfit_color_sheet.dart`, `outfit_palette.dart`):** Added 3 `28px` `_GradientColorSlider` bars (`اللون`, `قوة اللون`, `فاتح / غامق`) using `AlignmentDirectional` gradients + `_ColorRingThumbShape`, explicit HSL state, Obsidian Black & Crisp White presets, and opaque `sheetSurface` modal background.

---

## ADR-ENV-26: Six Curated Themes (3 Dark / 3 Light), Single-Source Theme State, Token-Driven Ambience & `phosphoricons_flutter` `AppIcons` Registry
**Date:** 2026-12-20 · **Status:** Approved by Owner · **Extends:** ADR-ENV-22

**Why:**
The app needed a modern, unified icon language and 3 additional chic themes balanced evenly across dark and light modes. During design review (Claude + Codex), three live architectural bugs surfaced:
1. `app_error_logs.theme` enforces `char_length(theme) <= 10`, so sending `'modern_twilight'` (15 chars) jammed the client error queue.
2. `themeModeProvider` and `themePresetProvider` were two sources of truth where `ThemeMode.light` took precedence in memory, preventing switching from Light to a Dark preset until restart.
3. `DayNightAmbience.resolve` and `StarrySkyOverlay` hardcoded `StarryTokens.dark/light` instead of reading `context.starry`, so `Modern Twilight` never displayed its own sky backdrop.

**What:**
- **6 Curated Themes (3 Dark / 3 Light):** Added `velvet_rose` (`مخملي وردي`, dark plum + silk rose), `warm_ivory` (`حرير دافي`, editorial cream linen + deep rose-burgundy), and `sage_morning` (`أخضر صباحي`, calm botanical sage daylight) alongside `dark`, `modern_twilight`, and `light`. All light themes disable night stars (`showStars = false`).
- **Single-Source Theme State:** `AppThemePreset` carries `isLight` and short `diagnosticsCode` (`dark`, `twilight`, `rose`, `light`, `ivory`, `sage`, all `<= 8` chars). `themePresetProvider` is the sole persisted source of truth (one-time migration from legacy `between_us_theme_mode`). `AppTheme.forPreset` maps presets cleanly to `ThemeData`.
- **Token-Driven Ambience:** `DayNightAmbience.resolve` accepts optional `StarryTokens? tokens`; `StarryBackdrop` and `StarrySkyOverlay` read `context.starry` directly and suppress starfields in light themes.
- **Hue Separation & Contrast:** `doNotDisturb` uses `#FF7A59` (Velvet Rose) and `#C93B2B` (Warm Ivory) so status dots stay `>= 25°` hue-separated from rose/burgundy accents; `controlBorder` meets WCAG `>= 3:1` across all 6 presets × 4 ambience phases.
- **Modern Icon System (`AppIcons`):** Replaced stock Material `Icons.*` across `lib/` with `phosphoricons_flutter: ^1.1.1` (Dart 3 native, zero Duotone, Regular + Fill `IconData` only) centralized in `lib/core/theme/app_icons.dart` with explicit per-icon `matchTextDirection` control (`true` only on directional glyphs: back, chevron, send, skipNext, signOut). Replaced raw `✨` emoji on `sweetJarDrawButton` with `AppIcons.sparklesFill`.
- **Scope Boundary:** Native Android/iOS home-screen widgets remain on Starry Twilight canvas in this pass.

---

## ADR-ENV-27: Eleven Poetic Themes (6 Night / 5 Daylight), Navy/Blue Family & Grouped Appearance Picker
**Date:** 2026-12-20 · **Status:** Approved by Owner · **Extends:** ADR-ENV-26

**Why:**
The owner requested warmer, more poetic Arabic/English display names for all existing themes (replacing literal labels like `أخضر صباحي` / `داكن` / `فاتح`), plus **5 new themes** — specifically **3 centered on navy and blue tones** across night and daylight, and **2 complementary warm tones**.

**What:**
- **Poetic Renames (persisted `id` values unchanged):**
  - `dark` → **ليل بينّا** / *Starry Us*
  - `modern_twilight` → **سحر الشفق** / *Twilight Glow*
  - `velvet_rose` → **ورد المخمل** / *Velvet Rose*
  - `light` → **غيمة لافندر** / *Lavender Cloud*
  - `warm_ivory` → **حرير وكريم** / *Warm Silk*
  - `sage_morning` → **نعناع الصبح** / *Morning Mint*
- **5 New Themes (total 11: 6 Night / 5 Daylight, all light themes starless):**
  - **Night (Navy/Blue + Warm):** `royal_navy` (**كحلي ملكي** / *Royal Navy*, wire code `royal`), `ocean_night` (**بحر الليل** / *Ocean Night*, wire code `ocean`), `mocha_night` (**قهوة بالليل** / *Midnight Mocha*, wire code `mocha`).
  - **Daylight (Navy/Blue + Warm):** `azure_breeze` (**نسيم السما** / *Azure Breeze*, wire code `azure`), `peach_glow` (**دفا الغروب** / *Peach Glow*, wire code `peach`).
- **Grouped Appearance Picker:** `SettingsScreen._showThemeSheet` splits presets into two sections — **ثيمات ليلية** (`AppIcons.moonFill`, 2×3 grid) and **ثيمات نهارية** (`AppIcons.sunFill`, 2-column grid) — capped at 82% viewport height with scrolling and automatic single-column fallback at `textScale > 1.3 || width < 340`.
- **Diagnostics Wire Code Safety:** All 11 `diagnosticsCode` values stay strictly `<= 10` characters (`dark`, `twilight`, `royal`, `ocean`, `rose`, `mocha`, `azure`, `light`, `ivory`, `sage`, `peach`).

---

## ADR-ENV-28: Theme-Aware Interactive Android Widget V2, Single-Source Dart Palette, 4-Frame Hug/Kiss Animation & `/widget_settings`
**Date:** 2026-12-20 · **Status:** Approved by Owner · **Extends:** ADR-ENV-20, ADR-ENV-23, ADR-ENV-26, ADR-ENV-27

**Why:**
The home-screen widget is the core emotional touchpoint of Between Us, yet previously remained frozen on the legacy dark Starry Twilight palette with hardcoded Kotlin/XML colors, drifted status dot colors, out-of-sync `drawable-nodpi` character PNGs (white mattress seam under Mohamed), stars colliding with partner names, no widget customization screen, and only a 2-frame animation loop.

**What:**
- **Supersedes Scope Boundary:** Native Android widgets now follow all 11 curated themes instead of staying frozen on Starry Twilight. iOS remains honestly deferred/unverified until macOS/iPhone & WidgetKit target wiring exist.
- **Single-Source Palette (`WidgetThemePalette`):** Dart derives 24 `wt_*` hex/flag keys directly from `StarryTokens` so Kotlin never duplicates theme colors or drifts (`wt_star = ''` and `wt_is_light = '1'` for all 5 Daylight themes).
- **Widget Settings (`WidgetSettings` + `/widget_settings`):** Persisted in `SharedPreferences` (`between_us_widget_settings`) and watched live by `widgetPayloadProvider`:
  - `widget_theme_mode` (`auto` | `custom`), `widget_theme_override`, `widget_theme_id`
  - 5 toggles: `widget_show_note`, `widget_show_availability`, `widget_show_labels`, `widget_show_sync`, `widget_anim_enabled`
  - Live Flutter design preview card (Small/Medium) + one-tap `requestPinAppWidget` MethodChannel (`API >= 26`).
- **4-Frame In-Widget Hug/Kiss Animation:** `widget_anim_flipper` upgrades from 2 to 4 smooth frames (`420ms` interval, `<= 240KB`/frame IPC budget) with heartbeat pulse, rising hearts, twinkling sparkles, themed aura glow, and full outfit recoloring; respects `widget_anim_enabled`.
- **Priority Hierarchy:** `1) Active Moment (4-frame animated or static)` → `2) Pending Request (accept / decline buttons)` → `3) Fresh Note Bubble` → `4) Rich Normal / Together Display`.
- **Visual Fixes:** Synced all 32 feathered PNGs to `drawable-nodpi/`; moved stars strictly to upper sky (`y <= 0.44f`) and hid them on Daylight themes; added `micro-header`, compact themed availability pills, remaining activity countdown, and dynamic light/dark button tinting.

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
| ADR-ENV-19 | First-Person Personalization, Coding/Homework, Outfit HEX & Rich Widget/Push | ✓ | Approved & Active |
| ADR-ENV-20 | Interactive Animated Home-Screen Widget & Background FCM Widget Sync | ✓ | Approved & Active |
| ADR-ENV-21 | UI/UX Audit Polish, Gender-Aware Interactions, Opaque Sheets & Widget Parity | ✓ | Approved & Active |
| ADR-ENV-22 | Audit-Driven UI/UX Polish, `can_call` Availability, `Modern Twilight` Theme & `together_im_here` Art | ✓ | Approved & Active |
| ADR-ENV-23 | Directional Kiss Scenes & `active_moment_requester` Widget Key | ✓ | Approved & Active |
| ADR-ENV-24 | Lifestyle Art Upgrades, Customizable Quick Little Notes & Action-Specific Verb CTAs | ✓ | Approved & Active |
| ADR-ENV-25 | Full 32-Scene Mask Completeness, Android HSL Parity & RTL-Aligned Integrated Outfit Sliders | ✓ | Approved & Active |

### Documentation Change Log (Non-ADR)
- **2026-12-08:** Restructured `docs/art/ART_PROMPTS.md` into `IDENTITY_LOCK_*` / `OUTFIT_SHAPE_*` / `PALETTE_LOCK` (`default-v1`), added neutral outfit reference sheets (`*_master_sheet_neutral.jfif`), dual Template + Generation-Ready modes for all 26 scenes (22 core + 4 gestures), and `CONSISTENCY_VALIDATION` pilot/atomic rules.

---

**Last Updated:** Day 16 (2026-12-16)
