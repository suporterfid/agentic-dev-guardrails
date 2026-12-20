---
id: index
type: index
status: active
date: 2026-12-20
summary: Brain index - objective, current state, weekly focus, active entries. Keep ≤150 lines.
---
# Brain index

## Objective
A lean, secure baseline (rules, skills, scripts, CI) for teams building software with coding agents, written for junior developers.

## Current state
- v1.2.0 tagged; install path works.
- Audit 2026-12-20: steps 1–7 of its fix order done (tests, partial PASS, CODEOWNERS, pinned CI, safer sync, dogfooding).
- Still open from the audit: see TASKS.md (permission hardening, brain-lint value checks, injection in new-entry/log-session, portability).

## This week's focus (max 3)
- Close remaining audit items → TASKS.md
- Enable "Require review from Code Owners" on main → .github/CODEOWNERS

## Active milestones
- 2026-12-20 v1.2.0 released → CHANGELOG.md

## Key decisions and constraints
- Audit hardening choices (tests in plain bash, partial PASS, drift on permission configs, pins) → docs/adr/0001-audit-hardening.md
- Changes to guardrail files are L3 → AGENTS.md

## Open risks
- CODEOWNERS is advisory until branch protection requires code-owner review — owner suporterfid

## Active entries
- brain/lessons/2026-12-20-audit-2026-12.md — audit findings and what they taught
- brain/bugs/2026-12-20-brain-lint-echoed-secrets.md — brain-lint echoed secrets (fixed)
