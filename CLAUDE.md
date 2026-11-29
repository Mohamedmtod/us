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

## Questions?

- **Contract question?** Check [docs/CONTRACTS.md](docs/CONTRACTS.md), then [docs/DECISIONS.md](docs/DECISIONS.md).
- **Day scope?** Read [docs/PLAN_10_DAYS.md](docs/PLAN_10_DAYS.md) for today.
- **My job?** Read your agent prompt in `.claude/agents/`.
- **Blocked?** Update [progress/day-NN.md](progress/day-NN.md) and `progress/STATUS.md`, then write in `progress/HANDOFF.md`.

**Go.**
