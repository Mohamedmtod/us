# RELEASE_CHECKLIST.md — Between Us

Honest status legend: ✅ verified · ⚠️ partially verified · ❓ unverified · ⏳ needs the owner

Last reviewed: Day 10 (2026-12-02). Environment lock (ADR-ENV-04): Flutter 3.47.7, Dart 3.13.5, Android SDK 36.

---

## 1. Release gates (run from `F:\dev\us`, with `TEMP`/`TMP` on `F:\dev\us\build\.tmp`)

| Gate | Command | Status (Day 10) |
|---|---|---|
| Static analysis | `flutter analyze` | ✅ clean |
| Unit + widget tests | `flutter test test/unit test/widget_test.dart test/widget` | ✅ all pass |
| Live backend tests | `flutter test test/integration/dayN_live_supabase_test.dart --dart-define-from-file=.env` (N = 1, 2, 4, 7, 8) | ✅ (Day 2 / Day 4 occasionally flaky; pass on rerun) |
| Live diagnostics RLS test | `flutter test test/integration/day10_diagnostics_live_test.dart --dart-define-from-file=.env` | ⏳ **needs the diagnostics migration applied** (see §2) |
| Release APK | `flutter build apk --release --dart-define-from-file=.env` | ✅ built (≈61 MB), installed and launched on RMX2170 |
| Secret/artifact audit | `git status --ignored`, `git diff --cached --name-only`, key-pattern scan (see §7) | ✅ |

## 2. Supabase (project `ustm`, ref `fpebzeokqccvtftqxzrq`)

1. **Apply pending migrations** (ADR-ENV-09: migrations only, never dashboard SQL):
   ```
   npx supabase migration list --remote          # confirm what is pending
   npx supabase db push --remote --dry-run       # preview
   npx supabase db push --remote                 # apply
   ```
   ⏳ `20261202000100_adr_env_14_app_error_logs.sql` (diagnostics) was **written and dry-run-verified but NOT applied**: the automation environment blocked the production push. Until it is applied the app keeps working: diagnostic events stay in the capped local queue and are flushed later.
2. After applying, verify retention scheduling (either is fine — the RPC also purges opportunistically):
   ```sql
   select jobname, schedule, command from cron.job where jobname = 'app_error_logs_retention';
   ```
3. **Auth → Confirm email:** it is currently disabled for development. ⏳ **Re-enable before real users sign up.**
4. **Edge Function secret:** `FIREBASE_SERVICE_ACCOUNT` must be the service-account JSON on **one line**. ✅ verified (parses; real push delivered on RMX2170 on 2026-12-02).
5. Confirm RLS on every table, including the new one:
   ```sql
   select tablename, rowsecurity from pg_tables where schemaname = 'public' order by 1;
   select * from pg_policies where tablename = 'app_error_logs';   -- must return 0 rows
   ```

### Reading client diagnostics (owner only — Supabase dashboard → SQL editor, or service role)
No in-app viewer exists by design. Clients can only *write* (via `report_client_error`).

Newest events (last 24 h):
```sql
select created_at, severity, source, operation, route, error_type, error_code,
       message, platform, app_version, locale, theme, context, user_id
from public.app_error_logs
where created_at > now() - interval '24 hours'
order by created_at desc
limit 100;
```
What is failing most (last 7 days):
```sql
select operation, error_type, error_code, count(*) as events,
       max(created_at) as last_seen, count(distinct user_id) as users
from public.app_error_logs
where created_at > now() - interval '7 days'
group by operation, error_type, error_code
order by events desc
limit 50;
```
Fatal / unhandled only:
```sql
select created_at, source, operation, message, stack_trace, app_version
from public.app_error_logs
where severity = 'fatal'
order by created_at desc
limit 50;
```
Privacy guarantee (ADR-ENV-14): never stores passwords, auth/FCM tokens, e-mails, invite codes, Little Notes, Sweet Jar text, welcome messages or display names. Rows are deleted after 30 days.

## 3. Android — release APK

- Build: `flutter build apk --release --dart-define-from-file=.env` → `build\app\outputs\flutter-apk\app-release.apk`.
- Fixed on Day 10 (would have broken release): `INTERNET` permission was only in the debug/profile manifests → added to the main manifest; app label is now "Between Us"; `allowBackup=false` (the session is stored locally).
- **Signing:** with no `android/key.properties` the release build is signed with the **debug key** — fine for sideloading to your own phones, **not for distribution**. To sign with your own key create a keystore and `android/key.properties` (both git-ignored):
  ```
  storeFile=C:\\path\\to\\between-us.jks
  storePassword=...
  keyAlias=...
  keyPassword=...
  ```
  Switching keys requires uninstalling the old build first (signature change).
- Install: `adb install -r --user 0 build\app\outputs\flutter-apk\app-release.apk` (or copy the APK to the phone). Package: `com.betweenus.between_us`.
- ✅ Verified on RMX2170 (release build, Android 12): launches, reaches Supabase (invalid-credentials error returned and shown in Arabic), not debuggable.
- ❓ Not verified for the release build: push delivery, widgets, long-run stability (FCM delivery was verified with the debug build; same code path).
- Notification channel `between_us_channel` is created at startup; if you reinstall after changing channel settings, clear app data.

## 4. iOS — unsigned IPA (Codemagic Free + SideStore/AltStore)

- Pipeline: `codemagic.yaml` (workflow `ios-unsigned-ipa`, pinned Flutter 3.47.7, `mac_mini_m2`, 60 min). Create the variable group `between_us_env` with `SUPABASE_URL` and `SUPABASE_ANON_KEY` (secure). Output: `build/ios/ipa/BetweenUs-unsigned.ipa`.
- ❓ **Never run:** no Mac and no Codemagic build was possible from this environment. The `xcode: 16.4` pin is unverified against Codemagic's current image list — if the build stops at "Xcode version", pick a listed version (keep it pinned).
- Statically validated: bundle id `com.betweenus.betweenUs`, deployment target 15.0, display name "Between Us", entitlements files present.
- **Known gaps (iOS):**
  - The WidgetKit extension sources exist (`ios/BetweenUsWidget`) but the extension is **not a target in the Xcode project** → no iOS widget until someone adds the target in Xcode (needs a Mac).
  - No `betweenus://` URL scheme in `Info.plist` → widget deep link is not wired on iOS.
  - Remote push is deferred (ADR-ENV-03): iOS uses in-app + local notifications only; no `GoogleService-Info.plist`.
  - App Groups with a free Apple ID are limited/stripped by sideloading.
- Sideload with SideStore/AltStore using a free Apple ID: apps expire after **7 days** and must be re-signed/refreshed; at most 3 sideloaded apps per Apple ID.
- All iOS behaviour is ❓ unverified until tested on an iPhone.

## 5. Installation notes

APK (tester / Tasbeeh's Android): enable "install unknown apps" for the file manager or use `adb install -r`. Open the app → create account or sign in → pair with the invite code. IPA: install SideStore once, then add `BetweenUs-unsigned.ipa`.

## 6. Known limitations / unverified (honest list)

- iOS: everything unverified (see §4). Android and iOS **home-screen widgets** were not added to a home screen on a real device (payload/logic is unit-tested only).
- Not assessed on device: Reduce Motion, haptics, background pause, animation smoothness, the Lottie art inside the full-screen takeover.
- Realtime: sub-second latency not measured; the emulator once missed a live event while foregrounded (recovered on resume); two live Realtime tests are occasionally flaky.
- Character art is still placeholder PNGs (22 scenes); drop approved art into `art-source/` and run `dart run tool/sync_character_assets.dart`.
- Invite-code 24 h expiry and unpair-via-UI were not exercised on devices in the final round (covered by live tests).
- RMX2170 darkens screenshots after midnight (device behaviour, not the app).

## 7. Secret / artifact audit (before every commit)

```
git status --ignored
git diff --cached --name-only | findstr /i ".env google-services service-account .jks .keystore key.properties .p8 .png .log"
```
Must be ignored and never committed: `.env`, `android/app/google-services.json`, `android/key.properties`, `*.jks`/`*.keystore`, `*.p8`, `service-account*.json`, `secrets/`, `art-source/`, `build/` (screenshots live only in `build/.tmp/`).

## 8. Deferred to V3

iOS remote push (APNs) and the WidgetKit target/deep link; in-app diagnostics viewer; final approved character art; additional locales; push preferences per partner event granularity; analytics beyond error diagnostics.
