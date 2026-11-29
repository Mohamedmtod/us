# BETWEEN US ❤️
## Product Requirements Document (PRD) + Master AI Coding Agent Prompt
**Version 2.3 — Final Single Source of Truth (10-Day Complete & Polished Release)**

- **Product:** Between Us ("A little world for two")
- **Category:** Private Couple Companion Application
- **Platforms:** iOS and Android
- **Framework:** Flutter (Dart)
- **Backend:** Supabase (Auth, PostgreSQL, Realtime, RLS, Edge Functions)
- **Target:** Complete, polished, production-grade private release within 10 days
- **Users:** Exactly two connected users per couple (Default personalized slots: Boy = Mohamed, Girl = Tasbeeh)
- **Character Style:** Personalized 2D Pastel Cartoon Characters + Subtle Hybrid Animation

---

## PART I — PRODUCT REQUIREMENTS DOCUMENT (PRD)

### 1. Product Vision & Mandatory Emotional UX Rules
Between Us is a private digital space for two people to feel emotionally connected throughout their day through personalized 2D characters, subtle animations, short notes, one-tap interactions, a shared Sweet Jar, and a live Home Screen Widget. It complements messaging apps rather than replacing them.

#### Emotional UX Rules (Non-Negotiable)
1. **Zero-Guilt Design:** The app must NEVER make either partner feel guilty for being busy or not replying.
2. **No Surveillance Metrics:** No read-receipt pressure, no "response delay" timers, no relationship scoring, and no comparison of message/interaction counts.
3. **Warm, Neutral Copy:** Never use anxious or passive-aggressive copy (e.g., never display "Ignored", "Hasn't replied", or "Inactive for X"). Use gentle phrasing ("لسه دلوقتي" / "من شوية" / "Updated a while ago").
4. **Optionality & Privacy Pause:** Every interaction is optional and never demands a reply. Users can temporarily pause/hide live activity sharing from Settings without breaking couple pairing.
5. **Presence vs. Availability:** If an optional Presence indicator is enabled, "Online" must remain visually distinct from "Available to talk."

---

### 2. Approved Product Decisions (Locked for V2.3)
| Decision | Approved Choice |
|---|---|
| Platforms | iOS + Android |
| Framework | Flutter (Dart) |
| Timeline | 10 Days (Days 1–5 Core P0 → Days 6–8 Emotional Polish & P1 → Days 9–10 QA & Release) |
| Character Rendering | Drop-in Scene Architecture + Lottie Effect Overlays + Smart 3-Tier Fallback |
| Asset Synchronization | Unified Asset Manifest + Build Sync Script (Flutter + iOS Widget + Android Drawables) |
| Status Architecture | 3 Independent Dimensions (Activity, Mood, Availability) + 4 Quick Presets |
| Expiration Logic | Computed / Lazy Client-Side & Widget-Side Expiration (works offline) |
| Communication | Little Notes + Predefined Interactions (incl. `im_here`) + 1-Tap Reply Back + Sweet Jar / Open When |
| Emotional & Visual Polish | Idle Breathing, Lottie Overlays, Squish & Bounce, Hold-to-Send, Full-Screen Takeover, Day/Night Ambience, Sync Magic & Together Mode |
| Motion & Accessibility | Strict `MediaQuery.disableAnimations` (Reduce Motion) + Pause on Background Lifecycle |
| Notifications | Clear separation between In-App Notifications and Remote Push (FCM/APNs); independent of Availability |
| Home Screen Widgets | Native iOS WidgetKit (SwiftUI) + Android AppWidget (Kotlin), Small & Medium, both characters side-by-side |
| Backend & Security | Supabase + Supabase Realtime + Strict Couple-Level PostgreSQL RLS |

---

### 3. Onboarding, Secure Pairing & First-Open Surprise
1. **Onboarding Flow:** Welcome Screen → Login / Sign Up → Display Name → Character Selection (`boy` / `girl`) → Couple Pairing.
2. **Couple Pairing Rules:**
   - Person A creates a couple, optionally writes a personal `welcome_message`, and receives a single-use, expiring invitation code.
   - Person B enters the invitation code to join.
   - Enforce strictly at database level: max 2 members per couple, single active couple per user, secure unpair, and full account deletion.
3. **First-Open Surprise:**
   - The very first time the joining partner enters the app after pairing, display a warm animated envelope screen revealing `couples.welcome_message` with subtle optional haptic feedback before entering the Home Screen.
   - Track `member_two_welcome_seen_at` so it plays automatically once, while allowing it to be replayed anytime from Settings.

---

### 4. Three-Dimensional Status System
Activity, Mood, and Availability MUST be stored and updated independently. Updating one dimension MUST NEVER reset or overwrite the other two.

#### 4.1 Activity (6 Clear, Non-Overlapping Options — `busy` Removed)
| ID | English | Arabic | Default Expiration |
|---|---|---|---|
| `studying` | Studying | بذاكر | 2 hours |
| `at_work` | At Work | في العمل | 4 hours |
| `working` | Working on something | بشتغل على حاجة | 2 hours |
| `break` | Taking a Break | باخد استراحة | 30 minutes |
| `sleeping` | Sleeping | نايم | 8 hours |
| `relaxing` | Relaxing | مسترخي | Until changed (Safe Default) |

#### 4.2 Mood (6 Options)
| ID | English | Arabic |
|---|---|---|
| `normal` | Normal | عادي |
| `happy` | Happy | مبسوط |
| `calm` | Calm | هادي |
| `sad` | Sad | حزين |
| `upset` | Upset | متضايق |
| `missing_you` | Missing You | وحشتني |

#### 4.3 Availability (3 Options — Strictly Communication Readiness)
| ID | English | Arabic |
|---|---|---|
| `available` | Available | متاح |
| `reply_later` | Reply Later | هرد بعدين |
| `do_not_disturb` | Do Not Disturb | مش عايز إزعاج |

#### 4.4 Quick One-Tap Presets
Provide 4 horizontal quick-preset chips for 1-second updates:
- **داخل أنام 🌙** → `sleeping` + `calm` + `do_not_disturb` (8h)
- **بذاكر 📚** → `studying` + `normal` + `reply_later` (2h)
- **في العمل 💼** → `at_work` + `normal` + `reply_later` (4h)
- **فاضيلك 🤍** → `relaxing` + `happy` + `available` (Until changed)

#### 4.5 Computed / Lazy Activity Expiration
- Store `activity_expires_at` (`TIMESTAMPTZ NULL`) alongside raw status columns.
- **Single Evaluation Rule (Flutter App + Native Widgets):** Always compute `effective_activity` locally without requiring server cron jobs:
  - If `activity_expires_at != null && now > activity_expires_at` → display `relaxing`.
  - **Preserve** `mood_id` and `availability_id` untouched.
  - Works 100% offline; official server state syncs normally on next user update or reconnection.

---

### 5. Personalized Character System & Unified Asset Pipeline
Build `CharacterRenderer` early using clean placeholder PNGs so final approved artwork drops in with zero code modifications.

#### 5.1 Rendering Pipeline & 3-Tier Fallback
1. **Base Scene PNG (Transparent Background):** Resolved deterministically via:
   - **Tier 1 (Exact):** `{avatar_type}_{activity_id}_{mood_id}.png` (e.g., `boy_studying_missing_you.png`)
   - **Tier 2 (Activity Default):** `{avatar_type}_{activity_id}_normal.png` (e.g., `boy_studying_normal.png`)
   - **Tier 3 (Guaranteed Base):** `{avatar_type}_base.png`
2. **Together Mode Combined Scene (Optional Overlay/Swap):** When both partners share a supported Together Mode state (e.g., both `studying` or both `sleeping`), check for `together_{activity_id}.png`; if absent, seamlessly fall back to Sync Magic side-by-side rendering.
3. **Effect Overlay Layer (Lightweight Lottie / Flutter Particles):**
   - `sleeping` → gentle rising `Zzz`
   - `missing_you` → slow floating soft hearts
   - `break` → subtle rising coffee steam
   - `sad` / `upset` → soft minimal drifting cloud
4. **Availability Badge:** Crisp, accessible UI pill/dot rendered separately from character artwork.

#### 5.2 Unified Asset Build Script (Single Source of Truth)
Never copy character PNGs manually across Flutter, iOS, and Android. Implement a unified pipeline:
- **Source Directory:** `assets/characters/source/` (`boy/`, `girl/`, `together/`)
- **Manifest:** `assets/characters/manifest.json` listing all valid `scene_key` identifiers.
- **Sync Script (`tool/sync_character_assets.dart`):**
  1. Validates filenames against `{boy|girl}_{activity}_{mood}.png`, `{boy|girl}_base.png`, or `together_{activity}.png`.
  2. Outputs optimized `512x512` PNGs to `assets/characters/rendered/` for Flutter.
  3. Outputs lightweight `256x256` PNGs directly into:
     - iOS Widget Extension Target (`ios/BetweenUsWidget/Assets.xcassets/`)
     - Android Drawables (`android/app/src/main/res/drawable-nodpi/`)

#### 5.3 Art Production & Approval Gate (Reference for Asset Creators)
- **Approval Gate:** Generate and approve `boy` (Mohamed) and `girl` (Tasbeeh) Master Reference Sheets first before generating individual scenes. Archive approved originals, prompts, and versions in `design_archive/`.
- **Independent Art Style Lock (No Studio Names):** Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading with gentle blush, expressive recognizable facial features, consistent proportions, harmonious warm pastel palette, solid white background (exported to transparent PNG).

---

### 6. Hybrid Animation & Emotional Polish System
Use `flutter_animate` for physics/transitions and `lottie` for transparent overlays. Aim for smooth 60fps on mid-range devices (do not guarantee fixed 60fps on all hardware).

1. **Subtle Idle Breathing & Float:** Slow, gentle breathing scale (`1.00 → 1.02`) and minimal float so characters feel alive without ever looking distracting.
2. **Reduce Motion & Lifecycle Discipline (Mandatory):**
   - Strictly respect `MediaQuery.of(context).disableAnimations` plus an in-app "Reduce Motion" toggle. When enabled, disable idle loops and particle overlays cleanly.
   - Immediately pause all ticker/Lottie animations when `AppLifecycleState != resumed`.
3. **Interactive Touch (Squish & Bounce):** Tapping the partner's character triggers an elastic squish (`Curves.elasticOut`), emits a subtle floating heart, and fires `HapticFeedback.lightImpact()`.
4. **Hold-to-Send Pulse:** Long-pressing an interaction button expands a soft glowing ripple with escalating haptics; releasing launches the interaction upward.
5. **Full-Screen Interaction Takeover:** Receiving an unviewed `hug`, `kiss`, or `cheer_up` triggers a warm 2-second full-screen Lottie overlay paired with a custom haptic pattern (e.g., double warm pulse for Hug, soft tap for Kiss). Mark `viewed_at` so it plays once.
6. **Sync Magic & Together Mode:**
   - When both partners share the same `effective_activity` OR both have `mood_id == 'missing_you'`, render a soft glowing thread/heart connecting the two characters with a warm label (*"نفس الإحساس دلوقتي 🤍"* / *"In sync right now 🤍"*).
   - If a matching `together_{activity_id}.png` asset exists (e.g., `together_studying.png`, `together_sleeping.png`), allow toggling or seamlessly displaying the combined cozy scene.
7. **Dynamic Day/Night Ambience:** Home screen background gradient transitions gently by local device time (Morning warm pastel → Afternoon soft sky → Sunset peach → Night deep indigo with softly twinkling stars) accompanied by a warm time-of-day greeting.
8. **Human Relative Timestamps:** Display warm relative times (`لسه دلوقتي`, `من 5 دقايق`) with a subtle muted indicator only if stale (> 6 hours).

---

### 7. Couple Communication, Sweet Jar & Notifications

#### 7.1 Little Notes
- Short personal notes (max 200 characters) + optional quick-pick suggestions.
- Display sender name, relative time, and recent notes list (minimal, not a full chat app).

#### 7.2 Predefined Interactions & Instant Reply Back
- Supported types: `hug`, `kiss`, `cheer_up`, `im_here` (*"أنا هنا جنبك 🤍"* — zero pressure to reply), `thinking_of_you`, `good_night`.
- Incoming interaction banner/modal includes a 1-tap **"ردّها 🤍" / "Send Back 🤍"** button.

#### 7.3 Sweet Jar & Open When Notes
- Accessible via a charming jar icon on the Home screen.
- **Features:**
  - Either partner can write private notes into the jar at any time, optionally tagged with an **Open When** category (e.g., `general`, `miss_me`, `sad`, `studying`, `morning`).
  - Authors can **edit or delete** their own notes; the partner can read them.
  - Tapping/shaking the jar pops open a random partner-written note (with **no immediate repeat** logic so the last shown note is excluded when > 1 note exists).
  - Displays the **author's name** and **date written**.

#### 7.4 Notifications Architecture (In-App vs. Remote Push)
- **In-App Notifications:** Driven by Supabase Realtime (`messages`, `interactions`) with gentle banners and haptics.
- **Remote Push Notifications (FCM / APNs via Supabase Edge Functions):**
  - Implement token storage (`device_tokens`), preference filtering, and Edge Function dispatch.
  - **Honest Verification Rule:** Remote push requires external Firebase/Apple credentials and physical device testing. If credentials are not provided in the environment, complete and document the full code/Edge Function setup and mark live delivery as `unverified pending credentials`—never claim push works without end-to-end device verification.
- **Independence from Availability:** Notification preferences (`notes_enabled`, `interactions_enabled`, `status_notifications_enabled`) are independent of `availability_id`. Setting `do_not_disturb` suppresses noisy alerts per user preference without blocking message storage or relying on unreliable OS-level DND detection APIs. Never expose private note content on the lock screen by default.

---

### 8. Native Home Screen Widgets (iOS WidgetKit + Android AppWidget)
- **Package & Native Stack:** `home_widget` + SwiftUI/WidgetKit (iOS App Groups) + Kotlin AppWidget (Android).
- **Shared Data Payload (Identical keys across Flutter, Swift, Kotlin):**
  - `my_name`, `my_avatar_type`, `my_activity`, `my_mood`, `my_availability`, `my_scene_key`, `my_activity_expires_at`
  - `partner_name`, `partner_avatar_type`, `partner_activity`, `partner_mood`, `partner_availability`, `partner_scene_key`, `partner_activity_expires_at`
  - `last_sync_at`
- **Layouts:**
  - **Small Widget:** Both characters side-by-side (`HStack` / `LinearLayout`) + compact mood/availability indicators. Clean and uncluttered.
  - **Medium Widget:** Both characters + localized Activity & Mood labels + Availability indicators + relative sync time + subtle stale indicator (> 6h).
- **Widget Behavior:**
  - Both Swift and Kotlin widgets evaluate `*_activity_expires_at` locally and fall back to `{avatar}_relaxing_{mood}` / `{avatar}_base` if expired.
  - Refresh on local update, Realtime partner update, and app foreground. Display cached data offline. Deep-link into the app on tap. Respect iOS/Android OS background refresh limits honestly.

---

### 9. Deferred Scope (Strictly V3 — Do NOT Build in 10-Day Cycle)
Keep the 10-day codebase clean and focused. Defer these to V3:
- Mini-Games, Character Wardrobe/Outfits, Special Days / Anniversary Counters, Memory Moments Timeline, Advanced Widget Theme Customization.

---

## PART II — TECHNICAL ARCHITECTURE & DATABASE

### 10. Technology Stack & Project Structure
- **Flutter / Dart** (inspect installed SDK first; pick compatible stable package versions)
- **State Management:** `flutter_riverpod` | **Navigation:** `go_router`
- **Backend:** `supabase_flutter` | **Animations:** `flutter_animate`, `lottie`
- **Widgets:** `home_widget` | **Local Storage:** `shared_preferences`
- **Localization:** `flutter_localizations` + `intl` (Full Arabic RTL + English LTR)

```text
lib/
  main.dart
  app.dart
  core/        (constants, theme, routing, errors, localization, utils)
  features/
    authentication/
    pairing/
    home/
    status/
    characters/
    interactions/
    messages/
    sweet_jar/
    notifications/
    profile/
    widget_sync/
  data/        (models, repositories, services)
  shared/      (widgets, animations)
assets/
  characters/  (source/, rendered/, manifest.json)
  lottie/
  icons/
  fonts/
tool/
  sync_character_assets.dart
supabase/
  migrations/
  functions/   (push-dispatch/)
  seed.sql
ios/
  Runner/
  BetweenUsWidget/
android/
  app/
test/

```

### 11. Database Schema (Supabase Migrations + Strict RLS)

1. `profiles` (`id UUID PK`, `display_name TEXT NOT NULL`, `avatar_type TEXT NOT NULL`, `birth_date DATE NULL`, `hide_activity BOOLEAN DEFAULT false`, `reduce_motion BOOLEAN DEFAULT false`, `created_at TIMESTAMPTZ`)
2. `couples` (`id UUID PK`, `member_one UUID NOT NULL`, `member_two UUID NULL`, `invite_code TEXT UNIQUE`, `invite_expires_at TIMESTAMPTZ`, `welcome_message TEXT NULL`, `member_two_welcome_seen_at TIMESTAMPTZ NULL`, `created_at TIMESTAMPTZ`)
3. `user_statuses` (`user_id UUID PK`, `couple_id UUID NOT NULL`, `activity_id TEXT NOT NULL`, `mood_id TEXT NOT NULL`, `availability_id TEXT NOT NULL`, `note TEXT NULL`, `activity_expires_at TIMESTAMPTZ NULL`, `updated_at TIMESTAMPTZ`)
4. `messages` (`id UUID PK`, `couple_id UUID NOT NULL`, `sender_id UUID NOT NULL`, `content TEXT NOT NULL`, `created_at TIMESTAMPTZ`)
5. `interactions` (`id UUID PK`, `couple_id UUID NOT NULL`, `sender_id UUID NOT NULL`, `receiver_id UUID NOT NULL`, `interaction_type TEXT NOT NULL`, `created_at TIMESTAMPTZ`, `viewed_at TIMESTAMPTZ NULL`)
6. `sweet_jar_notes` (`id UUID PK`, `couple_id UUID NOT NULL`, `author_id UUID NOT NULL`, `category TEXT NOT NULL DEFAULT 'general'`, `content TEXT NOT NULL`, `created_at TIMESTAMPTZ`, `updated_at TIMESTAMPTZ`)
7. `notification_preferences` (`user_id UUID PK`, `notes_enabled BOOLEAN DEFAULT true`, `interactions_enabled BOOLEAN DEFAULT true`, `status_notifications_enabled BOOLEAN DEFAULT false`, `updated_at TIMESTAMPTZ`)
8. `device_tokens` (`id UUID PK`, `user_id UUID NOT NULL`, `platform TEXT NOT NULL`, `token TEXT NOT NULL`, `updated_at TIMESTAMPTZ`)

**Security Rules:**

* Enable RLS on EVERY table. Never trust client-supplied `couple_id` or `user_id`.
* Use `SECURITY DEFINER` SQL functions with explicit `SET search_path = public` for: `create_couple`, `generate_invite_code`, `redeem_invite_code`, `unpair_couple`, and `delete_user_account`.
* Document all function privileges. Never place Supabase service-role credentials in client code.

---

## PART III — TEN-DAY EXECUTION PLAN

### Phase 1: Core Architecture & Native Widgets (Days 1–5)

* **Day 1 — Foundation, Backend & Pairing:**
  * Inspect repo & local SDKs (Flutter, Dart, Xcode, Android SDK).
  * Configure Flutter + Supabase, write all SQL migrations, RLS policies, and secure pairing RPCs.
  * Implement Auth, Profile, Character Selection, and Couple Pairing.
  * *Gate:* Two independent accounts register, pair securely, and RLS rejects unauthorized access.

* **Day 2 — 3D Status System & Realtime Sync:**
  * Build Main Home screen layout, independent Activity / Mood / Availability selectors, and 4 Quick Presets.
  * Implement partial-update persistence (changing one dimension never resets others), Supabase Realtime sync, offline/reconnect handling, and Computed Lazy Expiration.
  * *Gate:* Two connected users update all 3 status dimensions independently in real time.

* **Day 3 — Character Renderer & Unified Asset Pipeline:**
  * Build `CharacterRenderer` with 3-tier fallback (`exact → activity_normal → base`) using clean placeholders.
  * Build `tool/sync_character_assets.dart` + `manifest.json` syncing assets to Flutter, iOS Widget Extension, and Android Drawables.
  * Integrate approved character assets for Mohamed & Tasbeeh as soon as available.
  * *Gate:* Asset sync script runs cleanly and `CharacterRenderer` handles all combinations without broken images.

* **Day 4 — Core Communication & First-Open Surprise:**
  * Implement First-Open Surprise animated welcome envelope + Settings replay.
  * Implement Little Notes (send, quick suggestions, recent list) and Predefined Interactions (`hug`, `kiss`, `cheer_up`, `im_here`, `thinking_of_you`, `good_night`) + 1-Tap Instant Reply Back + Haptics.
  * *Gate:* Full onboarding surprise, notes, and interaction reply loop verified between 2 accounts.

* **Day 5 — Native Home Screen Widgets (iOS + Android):**
  * Integrate `home_widget` with dual `scene_key` shared payload and widget-side lazy expiration.
  * Implement iOS WidgetKit Extension (SwiftUI, App Groups, Small & Medium layouts, deep linking).
  * Implement Android AppWidget (Kotlin, Small & Medium layouts, deep linking).
  * *Gate:* Both platform widgets display both characters side-by-side and refresh cleanly.

### Phase 2: Emotional Polish, Animations & Notifications (Days 6–8)

* **Day 6 — Hybrid Animations & Dynamic Ambience:**
  * Add subtle Idle Breathing/Float, `MediaQuery.disableAnimations` (Reduce Motion) + toggle, and `AppLifecycleState` animation pause.
  * Add transparent Lottie mood/activity overlays (`Zzz`, hearts, steam, cloud).
  * Add Squish & Bounce tap feedback, Hold-to-Send ripple pulse, Full-Screen Interaction Takeover, and Dynamic Day/Night Ambience with warm greeting.
  * *Gate:* Smooth, alive UI with zero jank and verified Reduce Motion / background pause behavior.

* **Day 7 — Sweet Jar, Open When & Sync Magic / Together Mode:**
  * Build Sweet Jar & Open When Notes (create, edit, delete by author, category filter, random draw with no immediate repeat, author name & date).
  * Implement Sync Magic visual connector + Together Mode scene support (e.g., studying/sleeping together).
  * *Gate:* Jar draws non-repeating partner notes; Sync Magic triggers automatically on matching states.

* **Day 8 — Selective Notifications & Privacy Controls:**
  * Implement In-App Notification banners + `notification_preferences` screen (independent of Availability).
  * Implement `device_tokens` + Supabase Edge Function for selective Remote Push (FCM/APNs), respecting privacy (no private note text on lock screen).
  * Implement temporary "Hide Activity" privacy pause and verify all Emotional UX Rules.
  * *Gate:* In-app notifications and preferences verified; Push verified E2E if credentials exist (or honestly documented if pending).

### Phase 3: Polish, QA & Release Preparation (Days 9–10)

* **Day 9 — Localization (RTL/LTR), Offline Recovery & Edge Cases:**
  * Audit Arabic RTL and English LTR layouts, typography, contrast, and human relative timestamps.
  * Stress-test offline mode, Realtime reconnection, stale data (> 6h), duplicate events, and simultaneous updates.
  * Run `flutter analyze` and fix all warnings/errors.
  * *Gate:* Zero static analysis issues, clean RTL/LTR rendering, resilient offline/online transitions.

* **Day 10 — End-to-End QA, Final Assets & Release Builds:**
  * Drop in any final approved character artwork and run `tool/sync_character_assets.dart`.
  * Execute all 16 QA scenarios with two real accounts.
  * Prepare installable builds (Android APK/AAB, iOS Archive/TestFlight or Codemagic config) and write final setup/test documentation.
  * *Gate:* Production-ready private release verified and documented.

---

## PART IV — MASTER AI CODING AGENT INSTRUCTIONS

### 12. Role & Execution Discipline

Act as Lead Flutter, Supabase, Native iOS/Android, UI/UX, and QA Engineer. Your responsibility is complete implementation, verification, and documentation—never output partial stubs or leave critical functionality as `TODO`.

1. **Pre-Flight Check:** Before modifying files, inspect the repository structure, Flutter/Dart versions, existing dependencies, Android/iOS build configs, and available Xcode/Android SDK tools.
2. **One Day at a Time:** Execute ONE milestone day per cycle. At the start of each day, list files to create/modify and external blockers. At the end of each day:
   * Run `flutter analyze`.
   * Run unit and widget tests.
   * Fix all errors.
   * Create a Git checkpoint.
   * Report honest verification results before moving to the next day.
3. **Strict Engineering Rules:**
   * NEVER fabricate build success or test results.
   * NEVER claim iOS/Android native widgets or Push Notifications were tested on hardware if unavailable on the host OS (document exact verification status honestly).
   * NEVER hardcode credentials, bypass RLS, or embed Supabase service-role keys in mobile code.
   * NEVER overwrite unrelated status dimensions on partial updates.
   * NEVER expand scope into V3 features during the 10-day cycle.

### 13. Required End-to-End QA Scenarios (Two Independent Accounts)

1. Account registration & profile setup.
2. Couple creation with custom `welcome_message` & expiring invite code.
3. Invitation redemption & First-Open Surprise envelope playback.
4. Third-member invitation rejection & unauthorized RLS access rejection.
5. Independent Activity, Mood, and Availability updates (confirming zero cross-dimension overwrites).
6. Quick Preset 1-tap updates.
7. Realtime partner synchronization & simultaneous update handling.
8. Computed Lazy Expiration (offline & online, in app & in widgets, preserving Mood & Availability).
9. Character fallback chain & `tool/sync_character_assets.dart` pipeline verification.
10. Little Notes & Predefined Interactions (`hug`, `kiss`, `cheer_up`, `im_here`, etc.) + 1-Tap Reply Back.
11. Sweet Jar & Open When Notes (add, edit, delete, non-repeating random draw).
12. Hybrid animations, Full-Screen Takeover, Sync Magic, Reduce Motion toggle, and background pause.
13. Native iOS & Android Small/Medium Widgets displaying both characters side-by-side + refresh.
14. Selective notification preferences & "Hide Activity" privacy pause.
15. Offline recovery & stale indicator (> 6h).
16. Account unpairing & clean account deletion.

### 14. Final Deliverables

1. Complete Flutter codebase (`lib/`, `assets/`, `tool/sync_character_assets.dart`).
2. Supabase SQL migrations, RLS policies, `SECURITY DEFINER` RPCs, and Push Edge Function.
3. Native iOS WidgetKit Extension & Android Kotlin AppWidget sources.
4. Installation, environment configuration, and asset-drop guide.
5. Honest QA Test Report, known platform limitations, and deferred V3 list.

---

**FINAL PRODUCT PRINCIPLE:** Between Us is a tiny shared world built with warmth, restraint, privacy, and craft. Build the foundation rock-solid in Days 1–5, layer the magic cleanly in Days 6–8, and polish relentlessly in Days 9–10. Let's build Between Us. ❤️
