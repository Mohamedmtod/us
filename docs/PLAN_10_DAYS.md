# PLAN_10_DAYS.md — Daily Execution Plan & QA Scenarios

---

## Phase 1: Core Architecture (Days 1–5)

### Day 1 — Foundation, Backend & Pairing
**Primary Agent:** backend-agent + flutter-agent  
**Duration:** Full day

**Scope:**
1. **Supabase Setup:**
   - Migrate all 8 tables (see `docs/CONTRACTS.md`)
   - Enforce RLS on every table
   - Implement SECURITY DEFINER RPCs: `create_couple`, `generate_invite_code`, `redeem_invite_code`, `unpair_couple`, `delete_user_account`
   - Seed minimal test data (optional)

2. **Flutter Foundation:**
   - `flutter create between_us` (or use existing project structure)
   - Configure `supabase_flutter`, `go_router`, `flutter_riverpod`
   - Implement Auth (Firebase or Supabase Auth)
   - Create Profile creation flow (display_name input)
   - Create Character selection screen (boy/girl radio buttons)
   - Implement Couple pairing flow (create or join with invite code)

3. **Testing:**
   - Two independent accounts created via app
   - Couple pairing succeeds
   - RLS rejects unauthorized access (account B cannot read A's data)
   - `flutter analyze` clean
   - `flutter build apk` succeeds

**Gate Verification:**
- [ ] Two accounts paired successfully
- [ ] RLS enforced (unauthorized access blocked)
- [ ] No hardcoded credentials
- [ ] `flutter analyze` clean
- [ ] APK builds without errors

**Blockers:**
- If Supabase creation fails: "Blocked — [error]"
- If Flutter create fails: "Blocked — [error]"

---

### Day 2 — 3D Status System & Realtime Sync
**Primary Agent:** flutter-agent  
**Duration:** Full day

**Scope:**
1. **Status UI:**
   - Build Home screen layout (both characters placeholder, status selectors)
   - Implement Activity selector (6 options: studying, at_work, working, break, sleeping, relaxing)
   - Implement Mood selector (6 options)
   - Implement Availability selector (3 options)
   - Add 4 Quick Presets (presets chips)

2. **Status Logic:**
   - Partial-update persistence (changing Activity doesn't reset Mood/Availability)
   - Computed lazy expiration (`activity_expires_at` → effective_activity)
   - Offline support (computed locally, syncs on reconnect)

3. **Realtime Integration:**
   - Subscribe to partner's status updates
   - Display partner's status (Activity, Mood, Availability, activity_expires_at)
   - Handle simultaneous updates (no conflicts, last-write-wins acceptable)

4. **Testing:**
   - Two accounts connected
   - Each updates all 3 dimensions independently (verify zero overwrites)
   - Quick Preset 1-tap works
   - Partner sees updates in real-time (Realtime Subscription)
   - Offline: update locally, verify cached → reconnect → sync

**Gate Verification:**
- [ ] Two connected users
- [ ] All 3 dimensions update independently (zero overwrites)
- [ ] Quick Presets work
- [ ] Realtime syncing verified
- [ ] Offline → online recovery works
- [ ] `flutter test` passes
- [ ] `flutter analyze` clean

**Blockers:**
- If Realtime not working: "Blocked — [error]"

---

### Day 3 — Character Renderer & Unified Asset Pipeline
**Primary Agent:** native-widgets-agent  
**Duration:** Full day

**Scope:**
1. **CharacterRenderer Widget:**
   - Implement 3-tier fallback: exact → activity_normal → base
   - Render transparent PNG with clean placeholder art
   - Support Availability badge (separate UI pill)

2. **Asset Sync Script (`tool/sync_character_assets.dart`):**
   - Validate filenames against `manifest.json`
   - Export `512x512` to Flutter (`assets/characters/rendered/`)
   - Export `256x256` to iOS Widget (`ios/BetweenUsWidget/Assets.xcassets/`)
   - Export `256x256` to Android (`android/app/src/main/res/drawable-nodpi/`)

3. **Asset Integration:**
   - Create `manifest.json` with valid scene keys
   - Integrate placeholder PNGs
   - Verify sync script runs cleanly
   - (Drop in real approved art when available — no code changes needed)

4. **Testing:**
   - Asset sync script runs without errors
   - All 3 output directories populated correctly
   - CharacterRenderer displays all activity/mood combinations (via fallback)
   - No broken images

**Gate Verification:**
- [ ] Asset sync script clean
- [ ] All directories populated
- [ ] CharacterRenderer handles all combinations
- [ ] Fallback chain verified (Tier 1 → 2 → 3)
- [ ] No broken images
- [ ] `flutter analyze` clean

**Blockers:**
- If sync script fails: "Blocked — [error]"

---

### Day 4 — Core Communication & First-Open Surprise
**Primary Agent:** flutter-agent  
**Duration:** Full day

**Scope:**
1. **First-Open Surprise:**
   - Implement animated envelope screen (plays once on first join)
   - Display `couples.welcome_message` from creator
   - Track `member_two_welcome_seen_at`
   - Allow replay from Settings

2. **Little Notes:**
   - Implement send screen (max 200 chars, quick-pick suggestions)
   - Display recent notes list (sender name, relative time)
   - Realtime updates

3. **Interactions & Reply Back:**
   - Implement 6 interaction types: `hug`, `kiss`, `cheer_up`, `im_here`, `thinking_of_you`, `good_night`
   - Add haptic feedback
   - 1-Tap "Send Back" button on receive
   - Track `viewed_at` for full-screen takeovers

4. **Testing:**
   - Full onboarding surprise verified between 2 accounts
   - Notes send/receive in real-time
   - Interactions send/reply work
   - Haptics trigger

**Gate Verification:**
- [ ] First-Open envelope plays once
- [ ] Notes send/receive verified
- [ ] All 6 interaction types work
- [ ] Reply-back functional
- [ ] Haptics trigger
- [ ] `flutter test` passes

**Blockers:**
- If Realtime for interactions fails: "Blocked — [error]"

---

### Day 5 — Native Home Screen Widgets (iOS + Android)
**Primary Agent:** native-widgets-agent  
**Duration:** Full day

**Scope:**
1. **iOS WidgetKit Extension:**
   - Implement Small layout (both characters side-by-side)
   - Implement Medium layout (characters + labels + sync time)
   - App Groups configuration (data sharing with main app)
   - Timeline update on activity_expires_at
   - Deep linking to main app

2. **Android AppWidget:**
   - Implement Small & Medium layouts (Kotlin)
   - WorkManager scheduling at activity_expires_at
   - Payload sync via `home_widget`
   - Deep linking to main app

3. **Widget Payload:**
   - Shared keys (my_*, partner_*, last_sync_at)
   - Lazy expiration computed locally
   - Offline caching

4. **Testing:**
   - Both widgets display both characters side-by-side
   - Widgets refresh on status update
   - Widgets refresh on app foreground
   - Widgets evaluate expiration locally
   - Widgets deep-link correctly

**Gate Verification:**
- [ ] iOS widget Small + Medium layouts working
- [ ] Android widget Small + Medium layouts working
- [ ] Payload sync verified
- [ ] Expiration computed locally
- [ ] Deep links work
- [ ] iOS: "✓ verified on [device]" or "⚠️ unverified (simulator only)"
- [ ] Android: "✓ verified on real device"

**Blockers:**
- If iOS WidgetKit unavailable: "iOS widgets blocked — no Mac available"

---

## Phase 2: Emotional Polish & Notifications (Days 6–8)

### Day 6 — Hybrid Animations & Dynamic Ambience
**Primary Agent:** flutter-agent  
**Duration:** Full day

**Scope:**
1. **Idle Breathing & Float:**
   - Subtle character breathing (scale 1.00 → 1.02, 3s duration)
   - Minimal float animation

2. **Reduce Motion:**
   - Respect `MediaQuery.disableAnimations`
   - In-app Reduce Motion toggle
   - Pause animations when backgrounded

3. **Interactive Feedback:**
   - Squish & Bounce on character tap (`Curves.elasticOut`)
   - Floating heart on tap
   - `HapticFeedback.lightImpact()`

4. **Hold-to-Send:**
   - Long-press ripple pulse on interaction button
   - Escalating haptics
   - Release to send

5. **Full-Screen Takeover:**
   - Receiving hug/kiss/cheer_up shows 2s full-screen Lottie overlay
   - Custom haptic patterns
   - Mark `viewed_at` (plays once)

6. **Day/Night Ambience:**
   - Home screen gradient by local time (morning → afternoon → sunset → night)
   - Warm greeting text
   - Twinkling stars at night

7. **Testing:**
   - Smooth animations on mid-range Android device
   - Reduce Motion toggle disables idle loops + overlays
   - App lifecycle: animations pause when backgrounded
   - Haptics trigger appropriately

**Gate Verification:**
- [ ] All animations smooth (no jank)
- [ ] Reduce Motion works
- [ ] Background pause verified
- [ ] Full-screen takeover viewed_at tracked
- [ ] Day/Night ambience transitions smoothly
- [ ] Haptics tested
- [ ] `flutter analyze` clean

**Blockers:**
- If Lottie integration fails: "Blocked — [error]"

---

### Day 7 — Sweet Jar, Open When & Sync Magic / Together Mode
**Primary Agent:** flutter-agent  
**Duration:** Full day

**Scope:**
1. **Sweet Jar:**
   - Jar icon on Home screen
   - Either partner writes private notes (up to 200 chars)
   - Optional Open When category (general, miss_me, sad, studying, morning)
   - Authors can edit/delete their own notes
   - Tap/shake to draw random partner note (no immediate repeat when >1 note)
   - Display author name + date

2. **Sync Magic:**
   - Detect when both partners share same effective_activity OR both have mood_id='missing_you'
   - Display glowing thread/heart connecting characters
   - Show label: "نفس الإحساس دلوقتي 🤍" / "In sync right now 🤍"

3. **Together Mode:**
   - If together_{activity}.png exists (e.g., together_studying.png), allow display
   - Fall back to side-by-side Sync Magic if together image absent
   - Toggle in Settings (optional)

4. **Testing:**
   - Sweet Jar create/edit/delete works
   - Random draw respects no-immediate-repeat logic
   - Sync Magic triggers automatically on matching states
   - Together Mode scene display / fallback verified

**Gate Verification:**
- [ ] Sweet Jar full flow works
- [ ] Non-repeating random draw verified
- [ ] Sync Magic triggers correctly
- [ ] Together Mode scenes drop in without code changes
- [ ] No crashes on empty jar
- [ ] `flutter test` passes

**Blockers:**
- If Realtime for jar fails: "Blocked — [error]"

---

### Day 8 — Selective Notifications & Privacy Controls
**Primary Agent:** flutter-agent + backend-agent  
**Duration:** Full day

**Scope:**
1. **In-App Notifications:**
   - Gentle banner notifications from Realtime (`messages`, `interactions`)
   - Haptic feedback on receive

2. **Notification Preferences Screen:**
   - Toggle: notes_enabled, interactions_enabled, status_notifications_enabled
   - Independent from availability_id
   - Save to `notification_preferences` table

3. **Remote Push (Firebase FCM):**
   - Implement `device_tokens` table + token registration
   - Supabase Edge Function (`push-dispatch`): selective FCM dispatch
   - Service Account JSON in Supabase Secrets (Day 8 input: Firebase credentials)
   - **Honest Verification:** If Firebase credentials not available, mark as "In-App only — FCM unverified pending credentials"

4. **Privacy:**
   - Implement "Hide Activity" temporary pause (displays `relaxing` to partner, real data redaction at DB level)
   - Never expose private note text on lock screen by default
   - Respect user notification preferences

5. **Testing:**
   - In-App notifications verified
   - Preferences saved correctly
   - "Hide Activity" redacts data at DB level (partner sees `relaxing`)
   - If FCM available: test E2E (send message → notification on device)
   - If FCM not available: document "unverified — pending Firebase credentials"

**Gate Verification:**
- [ ] In-App notifications work
- [ ] Notification preferences save + respected
- [ ] "Hide Activity" redacts data at DB level
- [ ] Android FCM: "✓ verified" or "⚠️ unverified pending credentials"
- [ ] iOS APNs: "⚠️ unverified pending Apple credentials"
- [ ] `flutter analyze` clean

**Blockers:**
- If Firebase credentials unavailable: "FCM blocked — pending credentials" (acceptable; In-App notifications sufficient)

---

## Phase 3: Polish, QA & Release (Days 9–10)

### Day 9 — Localization (RTL/LTR), Offline Recovery & Edge Cases
**Primary Agent:** flutter-agent + qa-agent  
**Duration:** Full day

**Scope:**
1. **Localization Audit:**
   - Arabic (RTL) layout verification: all screens, correct text direction
   - English (LTR) layout verification
   - Font rendering (Tajawal or Cairo): proper ligatures, diacritics
   - Contrast & accessibility on both languages
   - Human relative timestamps: "لسه دلوقتي", "من 5 دقايق" (Arabic) + English equivalents

2. **Offline Resilience:**
   - Disconnect network, make local updates (status, notes, etc.)
   - Verify cached data displays
   - Reconnect, verify Realtime sync completes
   - No duplicate events on reconnection
   - Stale data (> 6 hours): show muted stale indicator

3. **Static Analysis:**
   - Run `flutter analyze`
   - Fix all warnings/errors
   - No LINTS ignored without justification

4. **Edge Cases:**
   - Simultaneous status updates from both partners
   - Rapid switching between offline/online
   - App background/foreground transitions
   - Character selection edge cases (missing asset fallbacks)

5. **Testing:**
   - RTL/LTR rendering on real devices
   - Offline → online sync verified
   - Stale indicator shows correctly (> 6h)
   - Zero static analysis warnings
   - No crashes on edge cases

**Gate Verification:**
- [ ] Arabic RTL layout correct
- [ ] English LTR layout correct
- [ ] Offline mode works
- [ ] Realtime sync verified on reconnect
- [ ] Stale indicator working
- [ ] `flutter analyze` clean (zero warnings)
- [ ] No crashes on edge cases
- [ ] `flutter test` passes

**Blockers:**
- If RTL layout broken: "Blocked — [error]"
- If offline sync fails: "Blocked — [error]"

---

### Day 10 — End-to-End QA, Final Assets & Release Builds
**Primary Agent:** qa-agent + all agents (final integration)  
**Duration:** Full day

**Scope:**
1. **Asset Finalization:**
   - Drop in approved character artwork
   - Run `tool/sync_character_assets.dart`
   - Verify all platforms receive final art

2. **Execute All 16 QA Scenarios (Two Real Accounts):**
   - [See QA Scenarios section below]

3. **Release Build Preparation:**
   - Build release APK: `flutter build apk --release --dart-define-from-file=.env`
   - Build release IPA (Codemagic or local if Mac available)
   - Document installation steps
   - Write final QA report

4. **Documentation:**
   - Installation guide for APK (adb install)
   - Installation guide for IPA (SideStore/AltStore)
   - Known platform limitations (iOS 7-day re-sign, etc.)
   - V3 deferred features list

5. **Testing:**
   - Final end-to-end verification on real devices
   - All 16 QA scenarios executed
   - No crashes, data loss, or RLS violations
   - Honest verification: mark features as "✓ verified" or "⚠️ unverified pending [reason]"

**Gate Verification:**
- [ ] All 16 QA scenarios executed
- [ ] No crashes on real devices
- [ ] RLS verified (unauthorized access blocked)
- [ ] Release builds succeed
- [ ] Documentation complete
- [ ] Final QA report written

**Blockers:**
- If QA scenario fails: document exact failure + reason
- If release build fails: "Blocked — [error]"

---

## 16 End-to-End QA Scenarios (Day 10)

**Prerequisites:** Two independent accounts, both registered and ready to pair.

1. **Account Registration & Profile Setup**
   - Create two new accounts via app
   - Each selects display name + character (boy/girl)
   - Both profiles saved to database
   - ✓ Verified on [device type]

2. **Couple Creation with Invite Code**
   - Account A: Create couple, write custom `welcome_message`
   - Receive single-use invite code (expires in 24h)
   - Code is unique + non-reusable
   - ✓ Verified on [device type]

3. **Invitation Redemption & First-Open Surprise**
   - Account B: Enter invite code on pairing screen
   - Couple successfully created (B becomes member_two)
   - B opens app → First-Open Surprise envelope plays
   - Displays A's welcome_message
   - Tracks `member_two_welcome_seen_at`
   - ✓ Verified on [device type]

4. **Third-Member Rejection & RLS Authorization**
   - Account C (unauthorized): Attempt to access couple data
   - RLS blocks access (401 Unauthorized)
   - C cannot read statuses, messages, or interactions
   - ✓ Verified on [device type]

5. **Independent Activity/Mood/Availability Updates (Zero Cross-Dimension Overwrites)**
   - Account A: Set Activity = `studying`
   - Mood = `missing_you`, Availability = `reply_later`
   - Account A: Update Activity to `break` (Mood & Availability unchanged)
   - Verify: Mood still `missing_you`, Availability still `reply_later`
   - ✓ Verified on [device type]

6. **Quick Preset 1-Tap Updates**
   - Account A: Tap "في العمل 💼" preset
   - Verifies: Activity = `at_work`, Mood = `normal`, Availability = `reply_later`, 4h expiry
   - Account B: Receives Realtime update
   - ✓ Verified on [device type]

7. **Realtime Partner Synchronization & Simultaneous Updates**
   - Account A: Update status
   - Account B: Receives Realtime update instantly (< 1s)
   - Both update simultaneously: no conflicts, last-write-wins
   - Both see correct final state
   - ✓ Verified on [device type]

8. **Computed Lazy Expiration (Offline & Online, App & Widgets, Preserving Mood & Availability)**
   - Account A: Set Activity = `studying` (2h expiry)
   - Offline: Wait 2+ hours (simulated or actual), app still displays `studying` locally
   - Online: Verify app shows `relaxing` (computed expiration)
   - Widget: Displays `relaxing` (computed locally in widget)
   - Mood & Availability unchanged
   - ✓ Verified on [device type]

9. **Character Fallback Chain & Asset Sync Pipeline**
   - `boy_studying_missing_you.png` exists: displays exact
   - Delete it, restart: displays `boy_studying_normal.png` (Tier 2)
   - Delete it, restart: displays `boy_base.png` (Tier 3)
   - `tool/sync_character_assets.dart` runs cleanly
   - All 3 output directories (Flutter, iOS, Android) populated
   - ✓ Verified on [device type]

10. **Little Notes & Predefined Interactions + 1-Tap Reply Back**
    - Account A: Send Little Note "Hey 🤍" (< 200 chars)
    - Account B: Receives Realtime notification, sees note
    - Account B: Taps "1-Tap Hug" button
    - Account A: Receives Realtime `hug` interaction
    - Account A: Sees "Send Back 🤍" button, taps it
    - Account B: Receives reciprocal `hug`
    - Haptic feedback triggers on both
    - ✓ Verified on [device type]

11. **Sweet Jar & Open When Notes (Add, Edit, Delete, Non-Repeating Random Draw)**
    - Account A: Tap jar icon → Write note "Miss you 💕" with category `miss_me`
    - Account A: Edit note, delete note (author controls)
    - Account B: Tap jar → Random draw shows A's note + author name + date
    - Account A: Writes second note (same category)
    - Account B: Tap jar twice → different notes (no immediate repeat)
    - ✓ Verified on [device type]

12. **Hybrid Animations, Full-Screen Takeover, Sync Magic, Reduce Motion Toggle, Background Pause**
    - Idle breathing: Character slowly scales 1.00 → 1.02 (smooth, not distracting)
    - Tap character: Squish + floating heart + haptic
    - Hold-to-send: Ripple pulse + escalating haptics
    - Receive `hug`: Full-screen 2s Lottie overlay + haptic pattern
    - Both partners same activity: Sync Magic glowing thread + "نفس الإحساس دلوقتي"
    - Toggle Reduce Motion ON: idle loops + overlays disabled
    - App background: animations paused
    - App foreground: animations resume
    - ✓ Verified on [device type]

13. **Native iOS & Android Small/Medium Widgets Displaying Both Characters + Refresh**
    - iOS Small Widget: Both characters side-by-side + compact indicators ✓
    - iOS Medium Widget: Both characters + labels + sync time ✓
    - Android Small Widget: Both characters side-by-side + compact indicators ✓
    - Android Medium Widget: Both characters + labels + sync time ✓
    - Update status in app: widgets refresh within OS limits
    - Tap widget: deep-links to app + returns context
    - ✓ Verified on [device type] (iOS: "unverified on simulator" if no iPhone)

14. **Selective Notification Preferences & "Hide Activity" Privacy Pause**
    - Settings: Toggle `notes_enabled`, `interactions_enabled`, `status_notifications_enabled` independently
    - Disable `notes_enabled`: no notifications for new notes
    - Account A: Enable "Hide Activity" → displays `relaxing` to partner (real data redaction at DB)
    - Account B: Cannot see A's real activity
    - ✓ Verified on [device type]

15. **Offline Recovery & Stale Indicator (> 6 Hours)**
    - Disconnect network, make local updates
    - Reconnect: Realtime sync completes without duplicates
    - Status stale > 6h: muted stale indicator shows
    - ✓ Verified on [device type]

16. **Account Unpairing & Clean Account Deletion**
    - Account A: Unpair couple → couple destroyed, both freed to re-pair
    - Account A: Delete account → all data destroyed, auth revoked
    - Verify: RLS blocks all subsequent access
    - ✓ Verified on [device type]

---

## Final Deliverables Checklist

- [ ] Complete Flutter codebase (lib/, assets/, pubspec.yaml)
- [ ] Supabase migrations + RLS policies
- [ ] iOS WidgetKit extension source
- [ ] Android AppWidget (Kotlin) source
- [ ] Asset sync script + manifest
- [ ] Installation guide (APK + IPA)
- [ ] Final QA report (all 16 scenarios documented)
- [ ] Known limitations (iOS 7-day re-sign, etc.)
- [ ] V3 deferred features list
- [ ] Release builds (APK/IPA)

---

**Last Updated:** Pre-Day 1
