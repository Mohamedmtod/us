# HANDOFF.md — Agent Communication

**Last Updated:** Day 8 Complete

---

## From Day 8 → Day 9 (`flutter-agent` & `qa-agent`)

### Landed on Day 8
✓ Verified `notification_preferences` & `device_tokens` schemas/RLS (`user_id = auth.uid()`), plus live ADR-ENV-07 `hide_activity` DB redaction  
✓ Built & deployed `supabase/functions/push-dispatch/index.ts` (`FCM HTTP v1`, preference gating independent of `availability_id`, lock-screen privacy copy, `UNREGISTERED` token cleanup)  
✓ Integrated `firebase_core` + `firebase_messaging` for Android `device_tokens` registration (iOS stays In-App/Local per `ADR-ENV-03`)  
✓ Built `/notifications` screen (`NotificationsScreen`), `hide_activity` Privacy Pause toggle in `SettingsScreen`, and Realtime `InAppBannerOverlay` with deduplication & haptics  
✓ QA: `flutter analyze` clean, 59 unit/widget tests pass, `day8_live_supabase_test.dart` passes, `app-debug.apk` built & installed on `RMX2170` (`--user 0`).  
⚠️ Open Secret Note: `FIREBASE_SERVICE_ACCOUNT` in Supabase Secrets currently has `len=1` (`{` only — truncated at first newline during Dashboard paste) and needs single-line minified JSON re-upload to enable live FCM send.

---

## Day 9 Scope Reminder (`flutter-agent` & `qa-agent`)
- Full Arabic RTL & English LTR visual/layout audit, contrast check, and human timestamps across all screens.
- Offline → online recovery testing (no duplicate events on reconnect) and >6h stale indicator verification.
- Edge cases: simultaneous partner updates, app background/foreground, missing character assets fallback.

**Hand off to: Day 9 `flutter-agent` & `qa-agent`**
