# Between Us — Agent Onboarding & Rules

**Welcome.** This is the single source of truth for agents working on "Between Us" — a private couple companion app for Mohamed and Tasbeeh.

---

## Quick Start (Read in Order)

1. **This file** (you are here): rules, ownership, protocol.
2. **[docs/CONTRACTS.md](docs/CONTRACTS.md)**: frozen shared contracts (enums, tables, routes, l10n keys, Riverpod shapes).
3. **[docs/DECISIONS.md](docs/DECISIONS.md)**: 12 ADRs (ADR-ENV-01..12), approved decisions, open questions.
4. **[progress/STATUS.md](progress/STATUS.md)**: today's work, blockers, agent.
5. **[docs/PLAN_10_DAYS.md](docs/PLAN_10_DAYS.md)**: scope for today's day.
6. **Your agent prompt** (`.claude/agents/{backend,flutter,native_widgets,qa}.md`): your mission.

---

## Agent Ownership (4 teams)

| Agent | Owns | Do NOT touch |
|---|---|---|
| **backend-agent** | `supabase/**`<br>`docs/CONTRACTS.md` (DB_SCHEMA section) | `lib/**`, migrations are your domain |
| **flutter-agent** | `pubspec.yaml`<br>`lib/core`, `lib/data`, `lib/features/**`<br>`lib/shared`, `assets/lottie` | Native widget code, migrations |
| **native-widgets-agent** | `ios/BetweenUsWidget`, `android/**/widget`<br>`assets/characters/**`<br>`tool/sync_character_assets.dart` | Dart business logic, DB |
| **qa-agent** | `test/**`<br>`progress/day-NN.md` (QA section)<br>`docs/PLAN_10_DAYS.md` (QA_SCENARIOS section) | Source code (report blockers only) |

---

## Non-Negotiable Rules

### 1. Honesty First
- **Never fabricate results.** If a test/build/widget didn't run, say so.
- **No unverified claims:** don't say "iOS widgets work" if you tested on Windows. Mark as "unverified pending iPhone."
- **Blockers are facts:** if you're blocked, say why. Don't proceed halfway.

### 2. Contracts Are Frozen (Day 1)
- Read [docs/CONTRACTS.md](docs/CONTRACTS.md) before coding anything.
- Enum IDs, table names, RPC signatures, widget payload keys, l10n keys, routes — these are locked.
- **Need a change?** Write it in [docs/DECISIONS.md](docs/DECISIONS.md) under a new ADR, then update CONTRACTS *before* coding.
- Coordinate via `progress/HANDOFF.md` before changing shared contracts.

### 3. Sequential Execution (No Parallel edits)
- One agent works on one day at a time.
- Main Orchestrator owns git commits, tags, merges (`day-NN-done`).
- Subagents propose changes to CONTRACTS, STATUS, DECISIONS — Orchestrator applies them.
- Use `progress/HANDOFF.md` for communication between agents.

### 4. Zero-Cost, No Credit Card
- **Supabase:** Free Tier only (Edge Functions included).
- **Firebase:** Spark Plan (FCM HTTP v1 + Service Account JSON in Supabase Secrets).
- **Android:** Direct APK, no Play Store.
- **iOS:** Codemagic Free (Unsigned IPA) + SideStore/AltStore + free Apple ID (Push conditional, App Groups limited, 7-day re-sign cycle). **Mark as "unverified" if untested on iPhone.**
- **Any paid feature is auto-rejected.**

### 5. Environment Lock (No Upgrades)
- Flutter 3.47.7, Dart 3.13.5, Android SDK 36 — fixed for 10 days.
- Run `flutter doctor` daily; report ! warnings.

### 6. Secrets & .gitignore
- ✅ In `.gitignore`: `.env`, `*.jks`, `*.p8`, `service-account*.json`, `secrets/`, `art-source/`, character art source files.
- ✅ Read `.env` via `--dart-define-from-file=.env` (CLI flag only, not `pubspec.yaml`).
- ✅ Supabase Secrets: Service Account JSON for FCM.
- ❌ **Never commit secrets.** Run `git status` before each commit.

### 7. Device Reality
- **Tasbeeh:** Android only (top priority: APK + AppWidget + stable FCM HTTP v1 → no constraints).
- **Mohamed:** iOS primary + old Android for testing (Realtime/Widget/Push from two accounts).
- iOS Feasibility Spike runs in parallel, not blocking Android.

---

## Daily Protocol

### Before You Start
1. Read `progress/STATUS.md` → what day, who's working, blockers.
2. Read `docs/PLAN_10_DAYS.md` → today's scope, files, gate, QA checklist.
3. Read `docs/CONTRACTS.md` → what you're locked into.
4. Read your agent prompt (`.claude/agents/{name}.md`).

### During Work
1. Create/update `progress/day-NN.md`:
   - Files you'll change.
   - Blockers up front.
   - QA approach.
2. Work. Run `flutter analyze` + `flutter test` often.
3. Commit incrementally with clear messages (mentioning CONTRACTS if needed).

### End of Day
1. **Report honestly:** what works, what's blocked, what's unverified.
2. Update `progress/day-NN.md` with results (copy actual test output or "test not run on device").
3. Run `git commit -m "day-NN: <summary>" && git tag day-NN-done`.
4. Update `progress/STATUS.md` → next agent, blockers.
5. Write `progress/HANDOFF.md` → what landed, what's next.

---

## Key ADRs (full list of 12 in docs/DECISIONS.md)

| ADR | Title | Impact |
|---|---|---|
| ADR-ENV-01 & 02 | iOS Feasibility Spike | Parallel to Day 1-2, prove Codemagic+SideStore+WidgetKit, mark "blocked" if unavailable. |
| ADR-ENV-03 | Android/iOS Push Split | Android: FCM HTTP v1 (Supabase Edge). iOS: In-App + Local. |
| ADR-ENV-04 | Environment Lock | Flutter 3.47.7, Dart 3.13.5, SDK 36 — no upgrades. |
| ADR-ENV-05 | Single Orchestrator | Orchestrator owns git/CLAUDE.md/CONTRACTS/DECISIONS/STATUS/HANDOFF. Subagents propose only. |
| ADR-ENV-06 | Secrets Audit | .env, keys, art-source → .gitignore, never committed. |
| ADR-ENV-07 | hide_activity Redaction | Real data redaction, not UI-only. |
| ADR-ENV-08 | Widget Expiration | iOS Timeline update + Android scheduling at activity_expires_at. |
| ADR-ENV-09 | DB Safety | No manual Supabase edits; migrations only. |

---

## File Structure At A Glance

```
F:\dev\us\
├── CLAUDE.md              ← You are here
├── AGENTS.md              ← Shorter version for non-Claude agents
├── docs/
│   ├── PRD.md             ← Full product spec (source of truth)
│   ├── PLAN_10_DAYS.md    ← Daily scope + QA_SCENARIOS
│   ├── ARCHITECTURE.md    ← Layers, routing, state mgmt
│   ├── CONTRACTS.md       ← Frozen enums, tables, keys (READ FIRST)
│   ├── art/
│   │   ├── ART_PROMPTS.md     ← Character generation prompts
│   │   ├── MOHAMMED_master_sheet.jfif
│   │   └── TASBEEH_master_sheet.jfif
│   ├── SETUP_GUIDE.md     ← Device setup, Secrets Audit, Zero-Cost rules
│   ├── DECISIONS.md       ← 12 ADRs, approved decisions
├── progress/
│   ├── STATUS.md          ← Today: day #, agent, blockers
│   ├── day-NN.md          ← Daily report (files, QA, honesty)
│   ├── HANDOFF.md         ← Communication between agents
│   └── reports/           ← QA detailed reports
├── .claude/
│   ├── agents/
│   │   ├── backend.md
│   │   ├── flutter.md
│   │   ├── native_widgets.md
│   │   └── qa.md
│   └── settings.json      ← Permissions
├── .env                   ← SUPABASE_URL, SUPABASE_ANON_KEY (in .gitignore)
├── .gitignore
└── [Flutter project created on Day 1]
```

---

## Deployment, Release & Cloudflare Hosting Rules (Permanent)

### 1. Permanent Cloudflare Hosting Architecture
- **Landing Page (Permanent QR Destination):** `https://between-us-mt.pages.dev`
- **Protected APK Download Endpoint:** `https://between-us-mt.pages.dev/api/download` (streamed via private R2 binding `APK_BUCKET` after session authentication)
- **Cloudflare Pages Project:** `between-us-mt` *(replaces the deleted `between-us` / `between-us-90l.pages.dev` project)*
- **Cloudflare R2 Bucket:** `between-us-releases` (`Standard` storage class; public `r2.dev` access is disabled)
- **R2 Object Key:** `downloads/between-us.apk`
- **Android Application ID:** `com.betweenus.between_us`
- **Current Published APK:** `1.0.0+2` (`76,791,769` bytes / `~73.2 MB`)
- **Permanent QR Code Files:** `deploy/qr/between-us-qr.png` and `deploy/qr/between-us-qr.svg`
- The permanent QR code encodes `https://between-us-mt.pages.dev` (NOT a version-specific APK URL) and must never need to change when publishing new releases.

### 2. APK Signing & Identity Rules — CRITICAL
- Every future production APK must use the exact same Android `applicationId` (`com.betweenus.between_us`) as the currently distributed application.
- **Actual Current Signing Reality (Verified `2026-12-20`):** `android/key.properties` does not exist in this repo. The live production APK (`1.0.0+2`, deployed `2026-12-20`, `77,887,279` bytes, SHA-256 `61906A1CF252AA2B1AA3EAB18038894FE5AFF2C2008C0EC9C54E9B515927C13E`) installed on Tasbeeh's phone is signed with this PC's Android debug keystore (`C:\Users\Mohamed Alaa\.android\debug.keystore`).
- **Seamless In-Place Android Update Rules (Mandatory for every future release):**
  1. **Never change, replace, or regenerate the signing keystore.** Do **NOT** create a new `android/key.properties` / `upload-keystore.jks` without explicit user approval, because switching certificates breaks Android in-place updates and forces an uninstall + re-login.
  2. **Always increment `versionCode`** (the `+<build>` number in `pubspec.yaml`, currently `1.0.0+2` → next `+3`, `+4`, …) for every new release.
  3. **Keep `applicationId` frozen** (`com.betweenus.between_us`).
  4. **Keep DB migrations & `SharedPreferences` strictly backward-compatible/additive** (never drop/wipe user tables or rename existing auth/prefs keys).
- **Never** modify, overwrite, delete, or regenerate existing signing credentials.
- **Never** expose Keystore passwords, signing credentials, or private keys in logs, agent instructions, Git commits, or reports.
- Before building or publishing an update, verify the signing configuration (`android/app/build.gradle.kts` and `android/key.properties`) and confirm compatibility with the currently distributed APK.
- If the active signing key is missing or its configuration cannot be verified, **STOP and ask the user**. Never attempt to fix it by generating another key.

### 3. Cloudflare Cost & Billing Rules
- Hosting must remain strictly on Cloudflare Free plans and included free quotas (Pages Free + R2 Free monthly allowance: 10 GB Standard storage, 1M Class A ops, 10M Class B ops, $0 egress).
- **Do not** upgrade to paid plans, purchase a custom domain, activate paid services/add-ons, use Infrequent Access storage, or authorize billing changes.
- Monitor R2 storage and operations against current free allowances. **Do not** assume exceeding a free allowance is automatically blocked (R2 has no $0 hard spending cap on standard accounts).
- Cloudflare's free quotas and pricing policies are not guaranteed forever and can change.
- If a payment method, billing activation, or paid feature is required, **STOP and ask the user first**.

### 4. Download Access & Privacy
- **Actual Current State:** Public `r2.dev` access on `between-us-releases` is **disabled**. The download portal is password-protected via Cloudflare Pages Functions using the Cloudflare Secret `PORTAL_PASSWORD` (never hardcoded or committed) and serves the APK through `/api/download` via the private `APK_BUCKET` R2 binding.
- Always describe access state truthfully — if access is ever switched to a public `r2.dev` URL, anyone with that URL can download the APK and it must never be described as password-protected or private.
- **Do not** change public-access, R2 exposure, or password-protection settings without explicit user approval.

### 5. Future APK Update Procedure
- Designated update script: `deploy/update-release.ps1`.
- Always inspect `deploy/update-release.ps1` before running it. Do not silently modify it or replace the established workflow.
- After a new production APK has been built, verified, and **explicitly approved for deployment**, `deploy/update-release.ps1`:
  1. Reads the current version from `pubspec.yaml`.
  2. Verifies `build/app/outputs/flutter-apk/app-release.apk` exists.
  3. Calculates its file size and SHA-256 checksum.
  4. Uploads the APK to `between-us-releases/downloads/between-us.apk` with `Cache-Control: no-cache, no-store, must-revalidate`.
  5. Updates private release metadata (`deploy/cloudflare-pages/lib/release-meta.json`).
  6. Redeploys `deploy/cloudflare-pages/public` (with Pages Functions and R2 binding) to `between-us-mt`.
  7. Verifies live portal health (`/api/session`) — follow up with authenticated download verification to confirm the new APK is served.
  8. Preserves `https://between-us-mt.pages.dev` and the QR codes in `deploy/qr/`.

### 6. MANDATORY AUTHORIZATION RULE — NEVER DEPLOY AUTOMATICALLY
This rule applies permanently to every future conversation and task in this project.

**You must NEVER deploy automatically.** This applies to:
- Cloudflare R2 APK uploads or replacing the currently published APK.
- Updating production release metadata.
- Cloudflare Pages production deployments.
- Running `deploy/update-release.ps1`.
- Any other action that changes the live production download or Cloudflare resources.

After completing development, bug fixes, testing, and APK building, proactively ask the user:

> "تم الانتهاء من التعديلات والاختبارات وبناء نسخة APK الجديدة. هل تريدني أن أنشر الإصدار الجديد على Cloudflare وأحدّث رابط التحميل الحالي؟"

Wait for explicit approval before executing the deployment workflow. If the user declines, continue local work if requested and leave production untouched.

- Building an APK locally is **NOT** deployment approval.
- Passing all tests is **NOT** deployment approval.
- Completing a feature is **NOT** deployment approval.
- A previous deployment approval does **NOT** authorize future deployments.
- Never interpret silence or ambiguous responses as approval.

### 7. iOS Build & GitHub Release Pipeline (Codemagic Free + SideStore)
- **Full Guide:** [docs/IOS_CODEMAGIC_WIDGET_PLAN.md](docs/IOS_CODEMAGIC_WIDGET_PLAN.md)
- **Workflow Config:** [codemagic.yaml](codemagic.yaml) (`ios-unsigned-ipa-release`)
- **Widget Target Script (macOS/Codemagic only):** [tool/add_ios_widget_target.rb](tool/add_ios_widget_target.rb) — never hand-edit `ios/Runner.xcodeproj/project.pbxproj` on Windows.
- **Trigger Rule:** Builds run **only** when pushing an `ios-v*` tag (e.g., `git tag ios-v1.0.0+2 && git push origin ios-v1.0.0+2`) or manually starting a build in Codemagic — **never** auto-triggered on normal pushes or on the rolling `ios-latest` release tag, to preserve Codemagic's 500 free min/month.
- **Rolling Release (Fixed Shortcut URLs):** Every build updates the **single fixed GitHub Release `ios-latest`** (deletes old `.ipa` assets and uploads fresh ones in-place — never creates duplicate releases) so iOS Shortcuts always download from the exact same URLs:
  - `https://github.com/Mohamedmtod/us/releases/download/ios-latest/BetweenUs-with-widget-unsigned.ipa`
  - `https://github.com/Mohamedmtod/us/releases/download/ios-latest/BetweenUs-unsigned.ipa`
- **Honesty Status:** iOS app and WidgetKit V2 remain **`unverified`** until built on Codemagic and tested on Mohamed's physical iPhone.

---

## Questions?

- **Contract question?** Check [docs/CONTRACTS.md](docs/CONTRACTS.md), then [docs/DECISIONS.md](docs/DECISIONS.md).
- **Day scope?** Read [docs/PLAN_10_DAYS.md](docs/PLAN_10_DAYS.md) for today.
- **My job?** Read your agent prompt in `.claude/agents/`.
- **Blocked?** Update [progress/day-NN.md](progress/day-NN.md) and `progress/STATUS.md`, then write in `progress/HANDOFF.md`.

**Go.**
