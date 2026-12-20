---
name: gr-finish
description: Definition of done and PR preparation by task level (L1/L2/L3) - run checks, fill the PR checklist, update the brain, report the final state. Use when a task looks complete, before the final commit or opening a PR.
---
# Finish

1. Run `scripts/gr/check.sh`. Only the summary is printed; on FAIL read the tail of the named log.
   RESULT means "passed what ran": report SKIP lines; never present a skipped check as passed (R1).
2. Fill `.github/pull_request_template.md` for the task level. Every box needs evidence (command, file, test name).
3. Update the brain: skill `gr-brain` (write steps).
4. L2+: run `gr-review` in a fresh context (advisory, not approval); fix or answer each finding.

Done when
- L1: check.sh PASS · diff = only the request (R8) · session logged.
- L2: L1 + test per acceptance criterion · regression test per bug · `gr-security` items resolved ·
  no secrets/real data (R2, R6) · docs and `.env.example` updated · brain entries updated · review done ·
  UI changed → `gr-ux` U1–U10 resolved, screenshots of key states (incl. 360 px) in the PR.
- L3: L2 + approved ADR · privacy triage recorded (`gr-privacy` rules met if applicable) ·
  design-system changes documented in `docs/design/design-system.md` ·
  permission and tenant-isolation tests · rollback plan · approval before merge by a senior who is not the author.
  No such person? Say "L3 pending independent review", keep the PR draft, never call it approved.
- Solo (`Review mode: solo` in AGENTS.md; missing → team): the owner may instead accept the risk in the PR. You draft the risk,
  what was not verified and the rollback; only the owner ticks the box. Report "solo accepted, no independent review".
  Not valid for user login/access control, payments, personal data or irreversible production changes that reach real
  customers: those stay pending until an outside person reviews them.

Final report (≤10 lines):
```
State: done | delegated to <who> | deferred to <date> | dropped (<why>)
Level: L1|L2|L3 — Changed: <paths>
Checks: <RESULT line from check.sh, incl. skipped steps>
Out of scope / open: <items or none>
Next step: <one action>
```
