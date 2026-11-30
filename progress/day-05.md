# Day 5 Report — Native Home-Screen Widgets (Android & iOS)

**Date:** 2026-12-01  
**Agents Executed (Sequential):** Orchestrator → `native-widgets-agent` → `flutter-agent` → `qa-agent`  
**Status:** ✅ Day 5 Complete (36 unit/widget tests + Debug APK + `RMX2170` install pass; iOS WidgetKit unverified on Windows)

---

## 1. Scope Completed

### Flutter Widget Sync (`lib/features/widget_sync/`, `lib/providers/widget_payload_provider.dart`)
- Added `home_widget: ^0.10.0` in `pubspec.yaml`.
- Created `WidgetPayloadBuilder`, `HomeWidgetAdapter`, `FlutterHomeWidgetAdapter`, and `HomeWidgetService` (`lib/features/widget_sync/data/home_widget_service.dart`) syncing all **15 locked payload keys** (`CONTRACTS.md` §6):
  - `my_name`, `my_avatar_type`, `my_activity`, `my_mood`, `my_availability`, `my_activity_expires_at`
  - `partner_name`, `partner_avatar_type`, `partner_activity`, `partner_mood`, `partner_availability`, `partner_activity_expires_at`
  - `last_sync_at`, `couple_id`, `sync_epoch`
- Wired `widgetPayloadProvider` (`lib/providers/widget_payload_provider.dart`) to sync automatically on local status changes, incoming Realtime partner updates, profile changes, and app resume (`HomeScreen` + `BetweenUsApp` deep-link handler for `betweenus://home`).

### Android Native AppWidgets (`android/app/src/main/`)
- Built `BetweenUsSmallWidgetProvider` and `BetweenUsMediumWidgetProvider` with `BetweenUsWidgetHelper` (`RemoteViews`, reading from `HomeWidgetPlugin.getData(context)`).
- Reads synced `256x256` character PNGs from `res/drawable-nodpi/` with 3-tier fallback (`{avatar}_{activity}_{mood}` → `{avatar}_{activity}_normal` → `{avatar}_base`).
- Evaluates `my_activity_expires_at` and `partner_activity_expires_at` locally in Kotlin (reverting to `"relaxing"` while keeping mood & availability).
- Schedules widget refresh at nearest future `*_activity_expires_at` via Android `AlarmManager` + `BetweenUsExpirationReceiver`.
- Configured `betweenus://home` deep-link tap action on both Small & Medium widgets (`AndroidManifest.xml`).
- Aligned `:home_widget` subproject Kotlin version in `android/settings.gradle.kts` (`2.4.0`) to match root AGP 9.1.0 / Kotlin 2.4.0.

### iOS WidgetKit Source (`ios/BetweenUsWidget/`, `ios/Runner/Runner.entitlements`)
- Authored complete SwiftUI / WidgetKit source (`BetweenUsWidget.swift`, `BetweenUsWidgetBundle.swift`, `Info.plist`, `BetweenUsWidget.entitlements`, `Runner.entitlements`):
  - App Group `group.com.betweenus.betweenUs`
  - `TimelineProvider` refreshing at nearest `*_activity_expires_at` (plus 15-min fallback)
  - Small (`systemSmall`) & Medium (`systemMedium`) layouts using `Assets.xcassets`, local activity expiry evaluation, warm sync label, and `betweenus://home` `widgetURL`.

---

## 2. QA Report — Day 5

### Tests Run (After Final Code Edit, `TEMP`/`TMP` on `F:\dev\us\build\.tmp`)
- `flutter analyze`: **`No issues found! (ran in 73.2s)`**
- `flutter test test/unit test/widget_test.dart test/widget`: **36 passed, 0 failed** (incl. `test/unit/domain/day5_widget_sync_test.dart` covering the 15 locked payload keys and local expiry fallback, plus `HomeScreen` tests with `_NoOpWidgetService`).
- `flutter build apk --debug --dart-define-from-file=.env`: **Succeeded** (`√ Built build\app\outputs\flutter-apk\app-debug.apk`, `475.1s`)
- `adb -s 326b22a7 install -r build\app\outputs\flutter-apk\app-debug.apk`: **Succeeded** (`Performing Streamed Install / Success`)

### Unverified / Pending User Action
- **iOS WidgetKit (`ios/BetweenUsWidget/*`):** ⚠️ **Unverified on Windows** — cannot compile or run `xcodebuild` / Simulator / iPhone on Windows; requires macOS / Codemagic + Xcode target linking and iPhone device testing in Day 10.
- **Android Launcher Widget Placement (`RMX2170`):** Manual verification on device home screen (adding Small & Medium widgets, confirming live update & `betweenus://home` tap launch).
