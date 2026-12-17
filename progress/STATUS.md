# Between Us (`بينّا`) — Project Status

**Current Day:** Day 17 (2026-12-16) — **UI/UX Audit Remediation + Blueprints A, B, C Complete**  
**Latest Verified Release APK:** `build/app/outputs/flutter-apk/app-release.apk` (`1.0.0+2`, `71.0MB`, installed on `RMX2170` & `emulator-5554`)

## Verified State
- **Database (`ustm` Production):** `20261216000100_adr_env_22_can_call_availability.sql` applied & verified (`availability_id` supports `available`, `can_call`, `reply_later`, `do_not_disturb`).
- **Character Pipeline:** 30/30 scenes synced (25 Core + 5 Gestures including `together_im_here`), Gate 0 masks verified (`max bleed 0.35% <= 0.50%`).
- **Static & Automated QA:** `flutter analyze --no-pub` = `0 issues`; `flutter test --no-pub` = `282 passed, 0 failed` (`~10` live integration tests skipped without `.env`).
- **Live Two-Device Android QA:** Verified on `RMX2170` (`326b22a7`, Tasbeeh) and `emulator-5554` (Mohamed) — see `artifacts/ui-review-after/` and `progress/day-17.md`.

## Unverified / Pending
- **iOS & WidgetKit:** `BetweenUsWidget.swift` (`can_call` color parity) is **unverified** (no macOS/iPhone environment).
- **Owner Actions (from earlier days):** Confirm Email toggle in Supabase Auth before final distribution; orphan test accounts cleanup if needed (`HANDOFF.md`).
