# HANDOFF.md — Agent Communication

**Last Updated:** Day 5 Complete

---

## From Day 5 → Day 6 (`flutter-agent`)

### Landed on Day 5
✓ `home_widget: ^0.10.0` integrated + `WidgetPayloadBuilder` syncing the 15 locked payload keys (`CONTRACTS.md` §6) on local status change, Realtime partner status updates, and app resume  
✓ Android Kotlin `BetweenUsSmallWidgetProvider` & `BetweenUsMediumWidgetProvider` reading `drawable-nodpi` 256x256 PNGs with 3-tier fallback, local `*_activity_expires_at` evaluation, `AlarmManager` (`BetweenUsExpirationReceiver`) nearest-expiry refresh, and `betweenus://home` deep link  
✓ Complete iOS WidgetKit SwiftUI source (`ios/BetweenUsWidget/*`, App Group `group.com.betweenus.betweenUs`) — marked unverified on Windows (requires Mac/iPhone)  
✓ QA: `flutter analyze` clean, 36 unit/widget tests pass, `app-debug.apk` built & installed on `RMX2170` (`326b22a7`).

---

## Day 6 Scope Reminder (`flutter-agent`)
- Add `flutter_animate` and `lottie` (plus lightweight assets under `assets/lottie/`, or animated fallback if needed).
- Wrap idle breathing/float in `RepaintBoundary`; implement squish/bounce + heart + haptic, hold-to-send ripple, and 2s interaction takeover (`hug`/`kiss`/`cheer_up`) updating `viewed_at` once.
- Pause animations when `MediaQuery.disableAnimations` OR `profiles.reduce_motion` OR `AppLifecycleState != resumed`, and expose `reduce_motion` toggle in Settings.
- Implement Day/Night ambience gradient (2s cross-fade), warm greeting, and night stars; ensure >=48dp touch targets and >=8px spacing (`ui-ux-pro-max`).

**Hand off to: Day 6 `flutter-agent`**
