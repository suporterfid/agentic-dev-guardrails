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
- v1.3.0 prepared (VERSION, CHANGELOG, README pin); tag after merge by the owner.
- Audit 2026-12-20: steps 1–7 of its fix order done (tests, partial PASS, CODEOWNERS, pinned CI, safer sync, dogfooding).
- Audit items 5, 12, 13 done too. Items 11, 14, 16, 18 done; all 18 audit findings addressed. main protected (PR + `guardrails` check).
- Second audit (base 1e22121): 6 findings + 2 new addressed; trusted gate and canonical external brain deferred (ADR 0002).

## This week's focus (max 3)
- Tag v1.3.0 after merge → CHANGELOG.md

## Active milestones
- 2026-12-20 v1.2.0 released → CHANGELOG.md

## Key decisions and constraints
- Audit hardening choices (tests in plain bash, partial PASS, drift on permission configs, pins) → docs/adr/0001-audit-hardening.md
- Independent verification limits, advisory AI review, read-only external context → docs/adr/0002-independent-verification.md
- Changes to guardrail files are L3 → AGENTS.md

## Open risks
- CODEOWNERS stays advisory while the repo has one maintainer; L3 here is "pending independent review" — owner suporterfid

## Active entries
- brain/lessons/2026-12-20-audit-2026-12.md — audit findings and what they taught
- brain/bugs/2026-12-20-brain-lint-echoed-secrets.md — brain-lint echoed secrets (fixed)
