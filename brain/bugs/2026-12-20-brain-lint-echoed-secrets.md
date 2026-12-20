---
id: bug-20261220-brain-lint-echoed-secrets
type: bug
status: done
date: 2026-12-20
tags: [security, brain-lint, sync, audit]
related: []
summary: brain-lint echoed matched secrets into CI logs; sync did not ignore secret files
---
## Context
Audit of 1b7358a (items 3 and 6): brain-lint used `grep -rn`, printing the matched line, so a leaked secret was republished in CI logs. sync.sh only added `.gr/logs/` to .gitignore, so `.env`/keys could be committed before CI scanning.

## Outcome / decision
brain-lint prints `file:line` only. sync.sh appends `.env`, `.env.*`, `!.env.example`, `*.pem`, `*.key`, `secrets/` to the target .gitignore (idempotent).

## Next step
none (pre-commit secret hook is a separate item)
