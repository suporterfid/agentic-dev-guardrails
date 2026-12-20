---
id: lesson-20261220-audit-2-watcher
type: lesson
status: active
date: 2026-12-20
tags: [audit, review, ci, sync]
related: [docs/adr/0002-independent-verification.md, brain/lessons/2026-12-20-audit-2026-12.md]
summary: Second audit: in-repo checks detect drift but cannot prove independent approval
---
## Context
Second audit of 1e22121: 6 findings (3 P1, 3 P2), all confirmed in the repo, 2 with caveats; 2 more found while verifying (README pinned v1.2.0 without fixes; install docs outside CODEOWNERS). The dry-run side effect was reproduced.

## Outcome / decision
Lesson: a check that runs from the branch it checks is a drift detector, not a gate; say so. Words matter too: an AI "approve" reads as human acceptance. Fixed dry-run, SKIP/N/A in RESULT, GR_REQUIRE, advisory review, docs; gate and external brain deferred (ADR 0002).

## Next step
Tag v1.3.0 after merge — suporterfid — 2026-12-21
