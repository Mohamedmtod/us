# Between Us — Agent Rules (Abbreviated)

**Read CLAUDE.md first.** This is a quick reference for non-Claude agents.

---

## Your Ownership

| Agent | Owns |
|---|---|
| **backend-agent** | `supabase/**`, DB_SCHEMA in CONTRACTS.md |
| **flutter-agent** | `pubspec.yaml`, `lib/core`, `lib/data`, `lib/features/**`, `lib/shared`, `assets/lottie` |
| **native-widgets-agent** | iOS/Android widgets, `assets/characters/**`, `tool/sync_character_assets.dart` |
| **qa-agent** | `test/**`, QA sections in docs |

---

## Rules (TL;DR)

1. **Read in order:** `progress/STATUS.md` → `docs/PLAN_10_DAYS.md` → `docs/CONTRACTS.md` → your agent prompt.
2. **Contracts are frozen.** Need to change? Propose in `docs/DECISIONS.md` (new ADR), update CONTRACTS, **then** code.
3. **Never fabricate results.** Tests/widgets untested on device? Mark "unverified."
4. **Zero-Cost only:** no credit card, no paid tiers.
5. **End of day:** honest report in `progress/day-NN.md`, update STATUS, tag with `git tag day-NN-done`.
6. **Secrets in .gitignore:** .env, *.jks, *.p8, service-account*.json — use `--dart-define-from-file=.env`.

---

## Communication

- Use `progress/HANDOFF.md` to talk to the next agent.
- Propose contract changes via `docs/DECISIONS.md` (ADR format).
- Blockers? Write in `progress/day-NN.md` + update `progress/STATUS.md`.

---

## Get Started

1. Read `CLAUDE.md` (full rules).
2. Check `progress/STATUS.md` (today's day, your role).
3. Read `docs/PLAN_10_DAYS.md` (scope for today).
4. Read `docs/CONTRACTS.md` (frozen shared contracts).
5. Read your prompt: `.claude/agents/{backend,flutter,native_widgets,qa}.md`.
6. **Work.** Commit daily with `git tag day-NN-done` at end of day.
7. **Report honestly.** What works, what's blocked, what's untested.

Good luck.
