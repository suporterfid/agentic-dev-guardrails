---
name: gr-intake
description: Clarify and scope an L2/L3 task before coding - restate, classify level, ask questions, write a spec with testable acceptance criteria, compare options for L3. Use at the start of any feature, bug fix, vague request or critical change.
---
# Intake

Goal: shared understanding in ≤5 questions, then a spec the human approves.

1. Restate the request in one sentence: problem, user, expected outcome.
2. Confirm the level (L1/L2/L3). For L3, name the trigger (auth, data, schema…).
3. Check for similar code: `rg -l <keyword>`; reuse before creating.
4. Ask ≤5 questions, highest impact first. Usual gaps: done criteria, expected volume,
   impact of failure, personal data (→ `gr-privacy`), SaaS/multi-tenant use.
5. Unanswered → write explicit assumptions.
6. Write `docs/specs/<yyyy-mm-dd>-<slug>.md` from `references/spec-template.md` (read it now).
   If the project already uses Spec Kit or OpenSpec, write the spec in that tool's format and location instead,
   keeping the Level, Privacy and UX lines.
7. L3 only: options table (criteria below) + recommendation + what would change it.
   On approval, write `docs/adr/NNNN-<slug>.md` from `references/adr-template.md`.
8. Stop and wait for approval.

L3 criteria: capacity at 12 months · SaaS/multi-tenant readiness · monthly cost ·
ops complexity · security/isolation · time to MVP · reversibility.

Output (≤15 lines): spec path, level, questions or assumptions, next step.
