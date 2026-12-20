# CONTRACTS.md — Frozen Shared Contracts

**Locked on Day 1.** Any changes require a new ADR in `docs/DECISIONS.md` + approval before code changes.

---

## 1. Activity IDs & Defaults

| ID | English | Arabic | Default Expiry |
|---|---|---|---|
| `studying` | Studying | بذاكر | 2 hours |
| `at_work` | Perfume Shop (Boy) / At University (Girl) | في الشغل / في الجامعة | 4 hours |
| `working` | Working / Home Chores (Girl) | بنضّف البيت | 2 hours |
| `coding` | Coding (ADR-ENV-19) | ببرمج | 2 hours |
| `homework` | Homework (ADR-ENV-19) | بكتب ملاحظات / بكتب واجبات | 2 hours |
| `break` | Taking a Break | باخد بريك | 30 minutes |
| `sleeping` | Sleeping | نايم / نايمة | 8 hours |
| `relaxing` | Relaxing | رايق / رايقة | Until changed (Safe Default) |

---

## 2. Mood IDs

| ID | English | Arabic |
|---|---|---|
| `normal` | Normal | عادي |
| `happy` | Happy | مبسوط |
| `calm` | Calm | هادي |
| `sad` | Sad | حزين |
| `upset` | Upset | متضايق |
| `missing_you` | Missing You | وحشتني |

---

## 3. Availability IDs

| ID | English | Arabic |
|---|---|---|
| `available` | Available | متاح |
| `can_call` | Call anytime (ADR-ENV-22) | تقدري ترني عليّ / تقدر ترن عليّ |
| `reply_later` | Reply Later | هرد بعدين |
| `do_not_disturb` | Do Not Disturb | مش عايز إزعاج |

---

## 4. Database Tables & Columns (RLS enforced on all)

### profiles
```sql
id UUID PK
display_name TEXT NOT NULL
avatar_type TEXT NOT NULL (enum: 'boy', 'girl')
birth_date DATE NULL (nullable, editable from Settings)
hide_activity BOOLEAN DEFAULT false
reduce_motion BOOLEAN DEFAULT false
outfit_color_hex TEXT NULL -- ADR-ENV-19: ^#[0-9A-Fa-f]{6}$ (Boy hoodie / Girl hijab)
outfit_secondary_hex TEXT NULL -- ADR-ENV-19: ^#[0-9A-Fa-f]{6}$ (Boy pants / Girl top)
outfit_tertiary_hex TEXT NULL -- ADR-ENV-19: ^#[0-9A-Fa-f]{6}$ (Girl skirt)
created_at TIMESTAMPTZ
```

### couples
```sql
id UUID PK
member_one UUID NOT NULL (fk: profiles.id)
member_two UUID NULL (fk: profiles.id)
invite_code TEXT UNIQUE (single-use, expiring)
invite_expires_at TIMESTAMPTZ
welcome_message TEXT NULL (member_one's message to member_two)
member_two_welcome_seen_at TIMESTAMPTZ NULL (tracks first-open envelope)
created_at TIMESTAMPTZ
```

### user_statuses
```sql
user_id UUID PK (fk: profiles.id)
couple_id UUID NOT NULL (fk: couples.id)
activity_id TEXT NOT NULL (fk: activity enum)
mood_id TEXT NOT NULL (fk: mood enum)
availability_id TEXT NOT NULL (fk: availability enum)
note TEXT NULL (optional activity note)
activity_expires_at TIMESTAMPTZ NULL (computed expiry)
updated_at TIMESTAMPTZ
```

### messages
```sql
id UUID PK
couple_id UUID NOT NULL (fk: couples.id)
sender_id UUID NOT NULL (fk: profiles.id)
content TEXT NOT NULL (max 200 chars)
created_at TIMESTAMPTZ
```

### interactions
```sql
id UUID PK
couple_id UUID NOT NULL (fk: couples.id)
sender_id UUID NOT NULL (fk: profiles.id)
receiver_id UUID NOT NULL (fk: profiles.id)
interaction_type TEXT NOT NULL (enum: 'hug', 'kiss', 'cheer_up', 'im_here', 'thinking_of_you', 'good_night')
created_at TIMESTAMPTZ
viewed_at TIMESTAMPTZ NULL (tracks full-screen takeover viewed once)
status TEXT NOT NULL DEFAULT 'sent' (enum: 'sent', 'accepted', 'rejected') -- ADR-ENV-15
responded_at TIMESTAMPTZ NULL (write-once, set by trigger on accept/reject) -- ADR-ENV-15
variant TEXT NULL ('cheek' | 'head' when interaction_type = 'kiss') -- ADR-ENV-15
```

### sweet_jar_notes
```sql
id UUID PK
couple_id UUID NOT NULL (fk: couples.id)
author_id UUID NOT NULL (fk: profiles.id)
category TEXT NOT NULL DEFAULT 'general' (enum: 'general', 'miss_me', 'sad', 'studying', 'morning')
content TEXT NOT NULL
created_at TIMESTAMPTZ
updated_at TIMESTAMPTZ
```

### notification_preferences
```sql
user_id UUID PK (fk: profiles.id)
notes_enabled BOOLEAN DEFAULT true
interactions_enabled BOOLEAN DEFAULT true
status_notifications_enabled BOOLEAN DEFAULT false
updated_at TIMESTAMPTZ
```

### device_tokens
```sql
id UUID PK
user_id UUID NOT NULL (fk: profiles.id)
platform TEXT NOT NULL (enum: 'android', 'ios')
token TEXT NOT NULL (FCM or APNs token)
updated_at TIMESTAMPTZ
```

### app_error_logs (ADR-ENV-14; write-only via RPC, owner-read only)
```sql
id UUID PK DEFAULT gen_random_uuid()
created_at TIMESTAMPTZ NOT NULL DEFAULT now()
user_id UUID NULL (fk: auth.users.id ON DELETE SET NULL)  -- derived from auth.uid(), never client-supplied
severity TEXT NOT NULL (enum: 'info', 'warning', 'error', 'fatal')
source TEXT NOT NULL (enum: 'flutter', 'platform', 'repository', 'ui', 'bootstrap', 'auth', 'routing', 'push', 'widget_sync', 'lifecycle')
operation TEXT NOT NULL (<= 80)
route TEXT NULL (<= 120)
error_type TEXT NOT NULL (<= 120)
error_code TEXT NULL (<= 60)
message TEXT NOT NULL (sanitized, <= 500)
stack_trace TEXT NULL (bounded, <= 4000)
platform TEXT NULL (<= 20), app_version TEXT NULL (<= 40), locale TEXT NULL (<= 10), theme TEXT NULL (<= 10)
context JSONB NOT NULL DEFAULT '{}' (allowlisted scalar keys only, <= 2000 bytes)
```
RLS enabled, **no** SELECT/UPDATE/DELETE policy; no table privileges for `anon`/`authenticated`. 30-day retention.
Never stores passwords, auth/FCM tokens, e-mails, invite codes, notes, jar text or any user-entered text.

---

## 5. Riverpod Provider Shapes (Type Hints)

```dart
// Auth State
final authProvider = StateNotifierProvider<AuthNotifier, User?>(...)

// Current Couple
final currentCoupleProvider = FutureProvider<Couple>(...) // read-only

// Current User Statuses (3 dimensions, independent)
final userStatusProvider = StateNotifierProvider<UserStatusNotifier, UserStatus>(...)

// Partner Statuses (Realtime synced)
final partnerStatusProvider = StreamProvider<UserStatus>(...)

// All Interactions (Realtime)
final interactionsProvider = StreamProvider<List<Interaction>>(...)

// Sweet Jar Notes (Realtime)
final sweetJarProvider = StateNotifierProvider<SweetJarNotifier, List<SweetJarNote>>(...)

// Character Scene (computed from activity + mood + fallback)
final characterSceneProvider = Provider<String>(...) // returns filename

// Notification Preferences
final notificationPrefsProvider = StateNotifierProvider<NotificationPrefsNotifier, NotificationPrefs>(...)

// Device Tokens
final deviceTokenProvider = FutureProvider<String>(...) // returns FCM/APNs token

// Supporting Providers (ADR-ENV-13)
final messagesProvider = StreamProvider<List<LittleNote>>(...)
final togetherModeEnabledProvider = StateProvider<bool>(...)
```

---

## 6. Widget Payload Keys (Shared across Flutter, iOS, Android)

Exact keys sent to `home_widget`:

```
my_name
my_avatar_type
my_activity
my_mood
my_availability
my_scene_key
my_activity_expires_at

partner_name
partner_avatar_type
partner_activity
partner_mood
partner_availability
partner_scene_key
partner_activity_expires_at

last_sync_at
pending_request     ('' | 'kiss' | 'hug' -- ADR-ENV-16)

latest_note_text    -- ADR-ENV-19 ('' if none or > 6h old)
latest_note_sender  -- ADR-ENV-19 ('me' | 'partner' | '')
latest_note_at      -- ADR-ENV-19 (ISO-8601 UTC or '')
my_outfit_primary   -- ADR-ENV-19 ('#RRGGBB' or '')
my_outfit_secondary -- ADR-ENV-19 ('#RRGGBB' or '')
my_outfit_tertiary  -- ADR-ENV-19 ('#RRGGBB' or '')
partner_outfit_primary   -- ADR-ENV-19 ('#RRGGBB' or '')
partner_outfit_secondary -- ADR-ENV-19 ('#RRGGBB' or '')
partner_outfit_tertiary  -- ADR-ENV-19 ('#RRGGBB' or '')

pending_request_id       -- ADR-ENV-20 (UUID string or '')
pending_request_variant  -- ADR-ENV-20 ('cheek' | 'head' | '')
active_moment_type       -- ADR-ENV-20 ('hug' | 'kiss' | 'cheer_up' | 'im_here' | 'thinking_of_you' | 'good_night' | '')
active_moment_variant    -- ADR-ENV-20 ('cheek' | 'head' | '')
active_moment_status     -- ADR-ENV-20 ('accepted' | 'rejected' | 'sent' | '')
active_moment_expires_at -- ADR-ENV-20 (ISO-8601 UTC or '', 3-minute TTL)
active_moment_requester  -- ADR-ENV-23 ('boy' | 'girl' | '')

widget_theme_id          -- ADR-ENV-28 (effective preset id from the 11 themes)
widget_theme_mode        -- ADR-ENV-28 ('auto' | 'custom')
widget_theme_override    -- ADR-ENV-28 (custom preset id or '')
widget_show_note         -- ADR-ENV-28 ('1' | '0')
widget_show_availability -- ADR-ENV-28 ('1' | '0')
widget_show_labels       -- ADR-ENV-28 ('1' | '0')
widget_show_sync         -- ADR-ENV-28 ('1' | '0')
widget_anim_enabled      -- ADR-ENV-28 ('1' | '0')

wt_bg_top                -- ADR-ENV-28 ('#RRGGBB')
wt_bg_mid                -- ADR-ENV-28 ('#RRGGBB')
wt_bg_bottom             -- ADR-ENV-28 ('#RRGGBB')
wt_glass                 -- ADR-ENV-28 ('#RRGGBB')
wt_border                -- ADR-ENV-28 ('#RRGGBB')
wt_text_primary          -- ADR-ENV-28 ('#RRGGBB')
wt_text_secondary        -- ADR-ENV-28 ('#RRGGBB')
wt_accent                -- ADR-ENV-28 ('#RRGGBB')
wt_on_accent             -- ADR-ENV-28 ('#RRGGBB')
wt_accent_on_surface     -- ADR-ENV-28 ('#RRGGBB')
wt_heart                 -- ADR-ENV-28 ('#RRGGBB')
wt_halo_boy              -- ADR-ENV-28 ('#RRGGBB')
wt_halo_girl             -- ADR-ENV-28 ('#RRGGBB')
wt_bubble_bg             -- ADR-ENV-28 ('#RRGGBB')
wt_bubble_me             -- ADR-ENV-28 ('#RRGGBB')
wt_bubble_partner        -- ADR-ENV-28 ('#RRGGBB')
wt_pill_bg               -- ADR-ENV-28 ('#RRGGBB')
wt_avail_available       -- ADR-ENV-28 ('#RRGGBB')
wt_avail_can_call        -- ADR-ENV-28 ('#RRGGBB')
wt_avail_reply_later     -- ADR-ENV-28 ('#RRGGBB')
wt_avail_do_not_disturb  -- ADR-ENV-28 ('#RRGGBB')
wt_star                  -- ADR-ENV-28 ('#RRGGBB' for Night, '' for Daylight)
wt_glow                  -- ADR-ENV-28 ('#RRGGBB')
wt_is_light              -- ADR-ENV-28 ('1' | '0')
```

---

## 7. Character Asset Naming

### Scene Files
```
{avatar_type}_{activity_id}_{mood_id}.png        (Tier 1 — exact)
{avatar_type}_{activity_id}_{activity_default}   (Tier 2 — smart per-activity default: sleeping→calm, break→upset?sad:happy, relaxing→happy, others→normal; then legacy _normal)
{avatar_type}_base.png                           (Tier 3 — always fallback)
together_{activity_id}.png                 (Optional — together scenes)
gestures/together_{gesture}.png            (Optional — gesture moment scenes: kiss_cheek, kiss_cheek_girl, kiss_head, kiss_head_girl, hug, sad, im_here)
```

### Sizes
- Flutter: `512x512` PNGs
- iOS Widget: `256x256` PNGs (into `ios/BetweenUsWidget/Assets.xcassets/`)
- Android Widget: `256x256` PNGs (into `android/app/src/main/res/drawable-nodpi/`)

### Availability Badge (Separate UI)
Rendered as a small `12x12` or `16x16` indicator dot/pill, NOT part of the character art.

---

## 8. L10n (Localization) Keys & Namespacing

### UI Strings (via `intl` + ARB)

Namespace: `app_messages`

```
// Status Activity Labels
activity_studying
activity_at_work
activity_working
activity_break
activity_sleeping
activity_relaxing

// Status Mood Labels
mood_normal
mood_happy
mood_calm
mood_sad
mood_upset
mood_missing_you

// Status Availability Labels
availability_available
availability_reply_later
availability_do_not_disturb

// Quick Presets (ADR-ENV-18 / ADR-ENV-19: base = boy, _girl = girl)
preset_sleeping_label (داخل أنام) / preset_sleeping_label_girl (داخلة أنام)
preset_studying_label (بذاكر)
preset_work_label (في محل العطور) / preset_work_label_girl (في الجامعة)
preset_coding_label (شغال برمجة) / preset_coding_label_girl (شغالة برمجة)
preset_free_label (فاضي) / preset_free_label_girl (فاضية)

// First-Person Voice & Avatar-Aware Egyptian L10n Rule (ADR-ENV-18 + ADR-ENV-19)
// Base key = AvatarType.boy subject/speaker (Mohamed -> Tasbeeh / Us);
// `_girl` suffix = AvatarType.girl subject/speaker (zero *_boy suffixes).
// Pre-avatar/shared screens, errors, confirmation dialogs, `welcomeEnvelopeEnterSpace`, generic buttons,
// and `notesEmpty` are gender-neutral.
// `_girl` twins cover: activity_{at_work,working,relaxing,sleeping}, mood_{happy,calm,sad,upset,missing_you},
// availability_{available,do_not_disturb}, status{Activity,Availability}Title,
// ambience{Morning,Afternoon,Sunset,Night}Greeting, interactionsSectionTitle, interactionRateLimitError,
// interaction_{cheer_up,thinking_of_you,good_night}, interactionsIncomingTitle, kissVariantSheetTitle,
// sweetJarCategoryMissMe, notes{InputHint,QuickPick1,QuickPick3,QuickPick4,RateLimitError}, statusPartnerEmpty,
// sweetJarInputHint, settings{NotificationsSubtitle,AppearanceSubtitle},
// welcomeEnvelopeTapToOpen, interaction{Accepted,Declined}Banner.
// Neutral UI polish keys (ADR-ENV-21): outfitSliderHue, outfitSliderLightness, outfitResetShort.

// Interactions
interaction_hug
interaction_kiss
interaction_cheer_up
interaction_im_here
interaction_thinking_of_you
interaction_good_night

// Buttons & UI
button_send
button_reply
button_reply_back
button_edit
button_delete

// Error messages (generic, never blaming)
error_offline
error_sync_failed

// Time labels
time_now (لسه دلوقتي)
time_minutes_ago (من X دقايق)
time_stale_indicator (Updated a while ago)
```

---

## 9. Routing (go_router paths)

```
/
  /splash
  /auth
    /login
    /signup
  /onboarding
    /display_name
    /character_select
  /pairing
    /create
    /join
  /home
  /welcome_envelope
  /settings
  /profile
  /notifications
  /sweet_jar
  /interaction_detail/:id
```

---

## 10. Interaction Types

```
'hug'
'kiss'
'cheer_up'
'im_here'
'thinking_of_you'
'good_night'
```

### Interaction Request Lifecycle (ADR-ENV-15)
- **Requestable types:** `'kiss'` (with optional `variant`: `'cheek'` | `'head'`) and `'hug'`. The other 4 types remain instant.
- **Status transitions:** `'sent'` → `'accepted'` or `'rejected'` only (enforced by `enforce_interaction_respond_only` trigger, receiver-only under RLS).
- **Expiry:** `'sent'` requests expire after 24 hours (hidden in UI; trigger rejects late responses with `P0001`). Daily `pg_cron` (when available) purges `'sent'` rows older than 30 days.

---

## 11. Sweet Jar Categories

```
'general'
'miss_me'
'sad'
'studying'
'morning'
```

---

## 12. Color Palette — "Starry Twilight" Theme

### Primary Colors
- **Primary Lavender:** `#9681D9` (Tasbeeh + buttons)
- **Deep Twilight Purple:** `#463181` (Light mode headings + backgrounds)
- **Midnight Navy:** `#082674` (Night ambience + Dark mode base)
- **Royal Blue:** `#3365CA` (Mohamed + secondary interactions)
- **Calm Teal:** `#2C7B91` (Available status + UI balance)
- **Deep Pine Teal:** `#0F4456` (Dark mode surfaces + widget night)

### Modes (11 Curated Presets — 6 Night / 5 Daylight, ADR-ENV-26 & ADR-ENV-27)
- **Night (stars enabled):**
  - **Starry Us / ليل بينّا** (`dark`, default, wire code `dark`): Gradient `#082674` → `#0F4456`, unified sheet `#102854`, text `#F5F3FF`, accent `#9681D9`
  - **Twilight Glow / سحر الشفق** (`modern_twilight`, wire code `twilight`): Gradient `#061338` → `#0D1B44`, glass `#13214E`, sheet `#152456`, accent `#A794F0`, text `#F5F3FF`
  - **Royal Navy / كحلي ملكي** (`royal_navy`, wire code `royal`): Gradient `#07142E` → `#0F254E`, glass `#142D5C`, sheet `#0D2044`, champagne-gold accent `#E8C47C`, `doNotDisturb` `#F28B9F`, text `#F5F7FF` / `#D0D9F2`
  - **Ocean Night / بحر الليل** (`ocean_night`, wire code `ocean`): Gradient `#071B36` → `#0C2E56`, glass `#113763`, sheet `#0B2547`, sky-blue accent `#7CC6FE`, `doNotDisturb` `#F28B9F`, text `#F0F8FF` / `#C8E0F4`
  - **Velvet Rose / ورد المخمل** (`velvet_rose`, wire code `rose`): Gradient `#1D0E1B` → `#32152A`, glass `#3A1B32`, sheet `#271223`, silk-rose accent `#E8A0B8`, `doNotDisturb` `#FF7A59`, text `#FFF5F8` / `#E5C7D3`
  - **Midnight Mocha / قهوة بالليل** (`mocha_night`, wire code `mocha`): Gradient `#1B1310` → `#2C1E18`, glass `#36251E`, sheet `#241914`, honey-caramel accent `#E6B07B`, `doNotDisturb` `#F27D94`, text `#FFF7F0` / `#E5D2C5`
- **Daylight (no stars):**
  - **Azure Breeze / نسيم السما** (`azure_breeze`, wire code `azure`): Gradient `#EAF3FC` → `#D9E8F8`, cards `#FAFCFF`, border `#C2D7F0`, classic-navy accent `#133C7A`, `doNotDisturb` `#B33245`, text `#0E1F3D` / `#3A4F73`
  - **Lavender Cloud / غيمة لافندر** (`light`, wire code `light`): Pastel `#F6F4FC`, cards `#FFFFFF`, text `#1B1438` / `#463181`, accent `#463181`
  - **Warm Silk / حرير وكريم** (`warm_ivory`, wire code `ivory`): Gradient `#FAF4EE` → `#F1E3D8`, cards `#FFFDFB`, border `#E2CFC4`, rose-burgundy accent `#8C3B55`, `doNotDisturb` `#C93B2B`, text `#24161A` / `#5F4A50`
  - **Morning Mint / نعناع الصبح** (`sage_morning`, wire code `sage`): Gradient `#DEE9D8` → `#CFDDC6`, cards `#F7FBF3`, border `#BDD0B4`, sage accent `#3F6B4A`, `doNotDisturb` `#B33245`, text `#152419` / `#3F5445`
  - **Peach Glow / دفا الغروب** (`peach_glow`, wire code `peach`): Gradient `#FDF1EA` → `#F7DFD2`, cards `#FFFBF8`, border `#EBCBC0`, terracotta accent `#9E3B2C`, `doNotDisturb` `#B01E5B`, text `#291714` / `#634843`
- **Diagnostics Wire Code Limit:** `app_error_logs.theme` enforces `char_length(theme) <= 10`; always send `AppThemePreset.diagnosticsCode` (`dark`, `twilight`, `royal`, `ocean`, `rose`, `mocha`, `azure`, `light`, `ivory`, `sage`, `peach`).
- **Widgets (ADR-ENV-28):** Android widgets consume the effective preset's `wt_*` hex palette derived from `StarryTokens` in Dart (`WidgetThemePalette`).
- **Availability Status Colors (Default Dark / Light):** `available` (`#2C7B91` / `#76AABF`), `can_call` (`#4DD0A1` dark / `#147A58` light), `reply_later` (`#FFD54F` / `#9A5B00`), `do_not_disturb` (`#F08FA1` / `#A83250`)

### Character Halos
- **Tasbeeh:** Gradients `#9681D9` / `#463181`
- **Mohamed:** Gradients `#3365CA` / `#2C7B91` / `#082674`
- **Sync Magic:** Gradient `#2C7B91` → `#9681D9`

---

## 13. Font (Arabic)

Primary: **Tajawal** (or **Cairo** as fallback)

---

## 14. Animations & Timings

- **Breathing:** scale `1.00` → `1.02`, duration `3s`, repeat infinite
- **Squish:** `Curves.elasticOut`, duration `400ms`
- **Lottie Overlays:** 2s duration (hug/kiss/cheer_up full-screen)
- **Hold-to-Send Ripple:** escalating haptic, 300ms–500ms hold threshold
- **Day/Night Gradient Transition:** gentle 2s transition on time change

---

## 15. ADRs (For Reference)

See `docs/DECISIONS.md` for all ADRs (ADR-ENV-01 to ADR-ENV-14).

---

## 16. Secure RPC Signatures (Supabase SQL)

```sql
create_couple(member_one_id UUID, welcome_message TEXT) → couples.id
generate_invite_code(couple_id UUID) → invite_code TEXT
redeem_invite_code(invite_code TEXT, member_two_id UUID) → couples.id
unpair_couple(couple_id UUID) → void
delete_user_account(user_id UUID) → void
-- Supporting RPCs (ADR-ENV-13):
get_partner_status() → TABLE(...)
upsert_my_status(...) → user_statuses
mark_welcome_seen(couple_id UUID) → TIMESTAMPTZ
-- Diagnostics (ADR-ENV-14):
report_client_error(p_severity TEXT, p_source TEXT, p_operation TEXT, p_route TEXT, p_error_type TEXT, p_error_code TEXT, p_message TEXT, p_stack_trace TEXT, p_platform TEXT, p_app_version TEXT, p_locale TEXT, p_theme TEXT, p_context JSONB) → UUID (NULL when rate-limited)
```

All use `SECURITY DEFINER` with explicit `SET search_path = public`.

---

**NO CHANGES TO THIS FILE WITHOUT ADR + APPROVAL.**
