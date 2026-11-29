# ARCHITECTURE.md — Technical Design & Data Flow

---

## 1. Project Structure

```
lib/
├── main.dart                    # App entry
├── app.dart                     # GoRouter setup, theme, localization
├── core/
│   ├── constants/
│   │   ├── activity_ids.dart
│   │   ├── mood_ids.dart
│   │   ├── availability_ids.dart
│   │   └── interaction_types.dart
│   ├── theme/
│   │   ├── colors.dart          # Starry Twilight palette
│   │   ├── typography.dart      # Tajawal/Cairo fonts
│   │   └── theme.dart           # Light/Dark theme
│   ├── localization/
│   │   ├── app_localizations.dart
│   │   ├── l10n/ (ARB files)
│   ├── routing/
│   │   └── routes.dart          # GoRouter config
│   ├── errors/
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   └── utils/
│       ├── timestamp_formatter.dart
│       ├── expiration_helper.dart
│       └── device_info.dart
├── features/
│   ├── authentication/
│   │   ├── presentation/
│   │   ├── data/
│   │   └── domain/
│   ├── pairing/
│   │   ├── presentation/
│   │   ├── data/
│   │   └── domain/
│   ├── home/
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   ├── widgets/
│   │   │   └── providers.dart  # Riverpod for home
│   │   ├── data/
│   │   └── domain/
│   ├── status/
│   │   ├── presentation/
│   │   ├── data/
│   │   └── domain/
│   ├── characters/
│   │   ├── presentation/
│   │   │   ├── character_renderer.dart
│   │   │   └── scene_provider.dart
│   │   ├── data/
│   │   └── domain/
│   ├── interactions/
│   │   ├── presentation/
│   │   ├── data/
│   │   └── domain/
│   ├── messages/
│   │   ├── presentation/
│   │   ├── data/
│   │   └── domain/
│   ├── sweet_jar/
│   │   ├── presentation/
│   │   ├── data/
│   │   └── domain/
│   ├── notifications/
│   │   ├── presentation/
│   │   ├── data/
│   │   └── domain/
│   ├── profile/
│   │   ├── presentation/
│   │   ├── data/
│   │   └── domain/
│   └── widget_sync/
│       ├── presentation/
│       ├── data/
│       │   └── home_widget_service.dart
│       └── domain/
├── data/
│   ├── datasources/
│   │   ├── supabase_datasource.dart
│   │   ├── local_storage.dart
│   │   └── device_tokens_service.dart
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── couple_model.dart
│   │   ├── status_model.dart
│   │   ├── interaction_model.dart
│   │   └── [others]
│   └── repositories/
│       ├── auth_repository.dart
│       ├── couple_repository.dart
│       ├── status_repository.dart
│       └── [others]
├── shared/
│   ├── widgets/
│   │   ├── character_animator.dart
│   │   ├── availability_badge.dart
│   │   └── [common widgets]
│   ├── animations/
│   │   ├── breathing_animation.dart
│   │   ├── lottie_overlays.dart
│   │   └── sync_magic_connector.dart
│   └── extensions/
│       ├── timestamp_extension.dart
│       └── activity_extension.dart
├── providers/
│   ├── auth_provider.dart       # Riverpod: auth state
│   ├── couple_provider.dart     # Riverpod: current couple
│   ├── user_status_provider.dart # Riverpod: user's 3D status (independent)
│   ├── partner_status_provider.dart # Stream: Realtime partner status
│   ├── character_scene_provider.dart # Computed: activity/mood → filename
│   ├── interactions_provider.dart # Stream: Realtime interactions
│   ├── sweet_jar_provider.dart   # State: sweet jar notes
│   ├── notification_prefs_provider.dart
│   └── widget_payload_provider.dart # Computed: home_widget payload
└── env_config.dart              # Dart defines from .env

assets/
├── characters/
│   ├── source/
│   │   ├── boy/
│   │   │   ├── boy_base.png
│   │   │   ├── boy_studying_normal.png
│   │   │   └── [all combinations]
│   │   ├── girl/
│   │   │   ├── girl_base.png
│   │   │   └── [all combinations]
│   │   └── together/
│   │       ├── together_studying.png
│   │       └── [optional together scenes]
│   ├── rendered/
│   │   ├── [512x512 exports for Flutter]
│   ├── manifest.json
├── lottie/
│   ├── zzz.json
│   ├── hearts.json
│   ├── steam.json
│   ├── cloud.json
│   ├── hug_takeover.json
│   ├── kiss_takeover.json
│   └── cheer_up_takeover.json
├── icons/
│   ├── jar_icon.svg
│   ├── envelope_icon.svg
│   └── [status icons]
└── fonts/
    ├── tajawal/
    └── cairo/

tool/
├── sync_character_assets.dart   # Build script: validates, renders, exports
├── gen_migrations.dart          # Optional: Supabase migration helper
└── [other CLI tools]

supabase/
├── migrations/
│   ├── 20250101120000_init_tables.sql
│   ├── 20250101120100_rls_policies.sql
│   ├── 20250101120200_secure_rpcs.sql
│   └── [versioned migrations]
├── functions/
│   ├── push-dispatch/
│   │   └── index.ts             # FCM HTTP v1 dispatch (Day 8)
│   └── [other edge functions]
└── seed.sql                      # Optional: test data

ios/
├── Runner/
├── BetweenUsWidget/
│   ├── BetweenUsWidget.swift    # Widget extension
│   ├── Assets.xcassets/
│   │   ├── [256x256 widget images]
│   └── [WidgetKit SwiftUI layouts]
└── Podfile

android/
├── app/
│   ├── src/
│   │   ├── main/
│   │   │   ├── AndroidManifest.xml
│   │   │   ├── res/
│   │   │   │   ├── drawable-nodpi/
│   │   │   │   │   ├── [256x256 widget images]
│   │   │   │   ├── layout/
│   │   │   │   └── values/
│   │   │   └── java/
│   │   │       └── [BetweenUsWidget AppWidget provider]
│   └── build.gradle

test/
├── unit/
│   ├── providers/
│   ├── repositories/
│   └── domain/
├── widget/
│   ├── [Flutter widget tests]
└── integration/
    └── [E2E scenarios]
```

---

## 2. State Management (Riverpod)

### Core Providers (All in `lib/providers/`)

#### Auth
```dart
final authProvider = StateNotifierProvider<AuthNotifier, User?>(...);
// user = null | User(id, email, displayName, avatarType)
```

#### Current Couple
```dart
final currentCoupleProvider = FutureProvider<Couple>(...);
// Readonly; fetched once on app launch
```

#### User's Status (3 Independent Dimensions)
```dart
final userStatusProvider = StateNotifierProvider<UserStatusNotifier, UserStatus>(...);
// UserStatus { activity, mood, availability, activity_expires_at }
// Mutations NEVER overwrite unrelated dimensions
```

#### Partner's Status (Realtime Streamed)
```dart
final partnerStatusProvider = StreamProvider<UserStatus>(...);
// Subscribes to Supabase Realtime `user_statuses` table
// Automatically computed expiration locally
```

#### Character Scene (Computed from activity + mood + fallback)
```dart
final characterSceneProvider = Provider<String>(...);
// Returns filename: 'boy_studying_missing_you.png' or fallback
// Recomputes when userStatus changes
```

#### All Interactions (Realtime)
```dart
final interactionsProvider = StreamProvider<List<Interaction>>(...);
// Realtime subscription; hides viewed_at logic
```

#### Sweet Jar Notes (Realtime)
```dart
final sweetJarProvider = StateNotifierProvider<SweetJarNotifier, List<SweetJarNote>>(...);
```

#### Notification Preferences
```dart
final notificationPrefsProvider = StateNotifierProvider<NotificationPrefsNotifier, NotificationPrefs>(...);
```

#### Widget Payload (Computed from status providers)
```dart
final widgetPayloadProvider = Provider<Map<String, String>>(...);
// Returns my_* and partner_* keys + last_sync_at
// Auto-syncs to home_widget on change
```

---

## 3. Data Flow

### Status Update Flow (3 Dimensions, Independent)

```
User Input (Activity selector)
    ↓
flutter_animate ripple → UserStatusNotifier.updateActivity(activity_id)
    ↓
UserStatusNotifier computes activity_expires_at locally
    ↓
Supabase: INSERT/UPDATE user_statuses (activity, mood, availability unchanged)
    ↓
StreamProvider notified (Riverpod cache invalidated)
    ↓
characterSceneProvider recomputes
    ↓
Home screen re-renders (new scene image)
    ↓
widgetPayloadProvider recomputes
    ↓
home_widget notified → platform widgets refresh
    ↓
Partner's StreamProvider notified (Realtime)
    ↓
Partner screen auto-updates (via partnerStatusProvider)
```

### Lazy Expiration Flow (Offline-Safe)

```
Local: activity_expires_at stored with status
    ↓
Computed locally: if now > activity_expires_at → effective_activity = 'relaxing'
    ↓
characterSceneProvider uses effective_activity (not raw activity_id)
    ↓
characterSceneProvider: boy_relaxing_[mood].png (or fallback)
    ↓
Offline: computed locally, no server needed
    ↓
Online: Realtime syncs real user_statuses; computed expiration still applied locally
```

---

## 4. Realtime Data Sync

### Supabase Realtime Subscriptions

```dart
// Listen to user_statuses changes (all couple members see partner updates)
supabaseClient
  .from('user_statuses')
  .on(SupabaseEventTypes.update, (payload) {
    if (payload.newRecord['user_id'] == partnerUserId) {
      // Partner updated status
      // Riverpod StreamProvider notified → UI re-renders
    }
  })
  .subscribe();

// Similar for interactions, messages, sweet_jar_notes
```

### Offline Handling

```dart
// If network disconnected:
// - local mutations stored in SharedPreferences
// - Riverpod StreamProvider continues emitting cached last value
// - App displays: "Offline" banner

// On reconnect:
// - Supabase Realtime automatically reconnects
// - StreamProvider receives full latest state
// - Local mutations synced if not already synced
// - No duplicates (last-write-wins via updated_at timestamp)
```

---

## 5. Character Rendering Pipeline

### 3-Tier Fallback (CharacterRenderer Widget)

```dart
class CharacterRenderer extends StatelessWidget {
  final String avatarType; // 'boy' or 'girl'
  final String activity;   // e.g., 'studying'
  final String mood;       // e.g., 'missing_you'

  String _resolveScene() {
    final scenes = [
      '${avatarType}_${activity}_${mood}.png',    // Tier 1 (exact)
      '${avatarType}_${activity}_normal.png',    // Tier 2 (activity default)
      '${avatarType}_base.png',                   // Tier 3 (guaranteed base)
    ];
    for (var scene in scenes) {
      if (AssetImage(scene).resolve(...).available) {
        return scene;
      }
    }
    return 'assets/characters/rendered/${scenes.last}';
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset(_resolveScene());
  }
}
```

### Asset Sync Script (`tool/sync_character_assets.dart`)

```dart
// 1. Validate source directory against manifest.json
// 2. Render 512x512 → assets/characters/rendered/
// 3. Export 256x256 to iOS: ios/BetweenUsWidget/Assets.xcassets/
// 4. Export 256x256 to Android: android/app/src/main/res/drawable-nodpi/
// 5. Update manifest.json with hashes (cache-busting)
// 6. Output: "✓ 24 scenes synced"
```

---

## 6. Animations & Polish

### Idle Breathing
```dart
Transform.scale(
  scale: 1.0 + (sin(animation.value * 2 * pi) + 1) / 100,
  child: Image.asset(scenePath),
)
// Runs continuously; paused when Reduce Motion ON or app backgrounded
```

### Hold-to-Send Ripple
```dart
GestureDetector(
  onLongPressDown: (_) {
    // Start ripple animation + escalating haptics
    _showRipple();
    _haptics.trigger('escalate');
  },
  onLongPressUp: () {
    // Send interaction + haptic pattern
    _sendInteraction();
  },
)
```

### Full-Screen Takeover (hug/kiss/cheer_up)
```dart
if (interaction.viewed_at == null && unviewedInteractions.contains(interaction.type)) {
  showModalBottomSheet(
    child: Lottie.asset('assets/lottie/${interaction.type}_takeover.json'),
  );
  _haptics.play(hapticPattern);
  updateViewed(interaction.id); // Mark viewed_at
}
```

### Day/Night Ambience
```dart
TimeOfDay now = TimeOfDay.now();
Color bgGradientStart, bgGradientEnd;

if (now.hour < 6) {
  bgGradientStart = Color(0xFF082674); // Midnight Navy
  bgGradientEnd = Color(0xFF0F4456);   // Deep Pine Teal
} else if (now.hour < 12) {
  bgGradientStart = Color(0xFFF9E5B8); // Warm Yellow (morning)
  bgGradientEnd = Color(0xFFE8DFF5);   // Soft Lavender
} else if (now.hour < 18) {
  bgGradientStart = Color(0xFFF5DCC8); // Soft Peach (afternoon)
  bgGradientEnd = Color(0xFFE8DFF5);
} else {
  bgGradientStart = Color(0xFF463181); // Deep Twilight Purple (sunset)
  bgGradientEnd = Color(0xFF082674);   // Midnight Navy (night)
}
```

---

## 7. Widget Sync (home_widget)

### Payload Keys (Shared across Flutter, iOS, Android)

```dart
final payload = {
  'my_name': userStatus.name,
  'my_avatar_type': userStatus.avatarType,
  'my_activity': userStatus.activity,
  'my_mood': userStatus.mood,
  'my_availability': userStatus.availability,
  'my_scene_key': '${userStatus.avatarType}_${userStatus.activity}_${userStatus.mood}',
  'my_activity_expires_at': userStatus.activity_expires_at?.toIso8601String() ?? '',
  
  'partner_name': partnerStatus.name,
  'partner_avatar_type': partnerStatus.avatarType,
  'partner_activity': partnerStatus.activity,
  'partner_mood': partnerStatus.mood,
  'partner_availability': partnerStatus.availability,
  'partner_scene_key': '${partnerStatus.avatarType}_${partnerStatus.activity}_${partnerStatus.mood}',
  'partner_activity_expires_at': partnerStatus.activity_expires_at?.toIso8601String() ?? '',
  
  'last_sync_at': DateTime.now().toIso8601String(),
};

// Update home_widget on userStatus or partnerStatus change
HomeWidget.saveWidgetData('payload', payload);
HomeWidget.updateWidget(name: 'BetweenUsWidget');
```

### iOS WidgetKit (SwiftUI)

```swift
// Reads payload from AppGroups shared container
// Evaluates expiration locally
// Renders Small & Medium layouts
// Deep-links to Flutter app on tap
```

### Android AppWidget (Kotlin)

```kotlin
// Reads payload via home_widget
// Schedules updates at activity_expires_at via WorkManager
// Renders Small & Medium layouts
// Deep-links to Flutter app on tap
```

---

## 8. Localization (RTL/LTR)

### L10n Keys

**Namespace:** `app_messages`

All UI strings stored in `lib/core/localization/l10n/app_messages_*.arb` (ar, en).

Example:
```json
// app_messages_ar.arb
{
  "activity_studying": "بذاكر",
  "activity_at_work": "في العمل",
  "mood_missing_you": "وحشتني",
  ...
}

// app_messages_en.arb
{
  "activity_studying": "Studying",
  "activity_at_work": "At Work",
  "mood_missing_you": "Missing You",
  ...
}
```

### RTL/LTR Support

```dart
// In app.dart
MaterialApp(
  localizationsDelegates: [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ],
  supportedLocales: [
    Locale('ar'),
    Locale('en'),
  ],
  locale: Locale('ar'), // Default Arabic RTL
)
```

Widgets auto-flip layout direction via Flutter's RTL support. Never hardcode text direction.

---

## 9. Error Handling & Logging

### Exceptions

```dart
class CoupleException implements Exception {
  final String message;
  CoupleException(this.message);
}

class RLSException implements Exception {
  final String message; // e.g., "Unauthorized: cannot read couple data"
  RLSException(this.message);
}
```

### Logging

```dart
// Use simple stdout logging during dev (no Firebase Analytics)
print('[INFO] Status updated: activity=$activity, expires_at=$expiresAt');
print('[ERROR] Supabase Realtime disconnected: ${error.message}');
```

---

## 10. Testing Strategy

### Unit Tests
- Expiration logic (offline computed expiration)
- Status independence (no cross-dimension overwrites)
- Character fallback chain
- Timestamp formatting

### Widget Tests
- Animation pausing on background
- Reduce Motion toggle
- UI layout (RTL/LTR)
- Widget payload generation

### Integration Tests
- Two accounts pairing
- Status update + Realtime sync
- Offline → online recovery
- RLS authorization (unauthorized access blocked)

---

## 11. Performance & Optimization

### Riverpod Caching
- Providers cache aggressively; Realtime StreamProvider invalidates on server change
- UI rebuilds only affected widgets (not entire app)

### Asset Optimization
- Character images: 512x512 for Flutter, 256x256 for widgets
- Lottie animations: optimized JSON (gzip-compressed)
- No full-screen video or large GIFs

### Battery & Network
- Animations pause when backgrounded
- Realtime subscriptions pause/resume with app lifecycle
- Lazy expiration computed locally (no polling server)

---

**Last Updated:** Pre-Day 1
