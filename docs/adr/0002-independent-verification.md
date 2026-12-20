# ADR 0002 — Independent verification and external context (second audit)

Date: 2026-12-20 · Status: proposed — L3 pending independent review (see ADR 0004) (requested by the owner: "resolva todos os achados") · Level: L3
Note (2026-12-20): merged in PR 6 with no independent human review recorded on GitHub; `main` requires 0 approvals and has one
maintainer. A later review must be recorded as post-merge, with its own date.

## Context
The second audit (base 1e22121) found that drift, brain-required and CI run from the candidate branch, so they
detect drift but do not prove independent approval; that the AI review used "approve"; that `check.sh` could say
PASS with checks skipped; that `--dry-run` created a missing target; and that install docs pinned a tag without
the first audit's fixes.

## Decisions (option chosen · alternative rejected)
1. Document the limits ("Who watches the watcher?" in README) and require human, non-author review of guardrail
   changes · claiming the in-repo checks are an independent gate (false: the PR can edit them).
2. AI review is advisory: verdict `no blocking findings | changes required`; L3 with no independent reviewer stays
   "pending independent review" · keeping "approve" (reads as human acceptance).
3. `check.sh` names skipped steps in RESULT, separates N/A, and `GR_REQUIRE` (repo variable in CI) makes chosen
   steps mandatory · failing on any SKIP (would break installs without optional tools).
4. External context only as read-only complement in phase 1, no connector or OAuth in the kit · a transparent
   replacement of `brain/` (gates assume `brain/`; no auditable receipt yet).
5. Release v1.3.0 so the README install gets the fixes · keep pointing at v1.2.0.

## Deferred (separate work, own spec and ADR)
- Trusted gate that evaluates PR files as data from a source outside the candidate branch (org rulesets /
  required workflows) — deferred to 2027-02-15.
- Canonical external brain (local config outside the repo, minimal receipt, CI validation of format, scope, link
  and authorized exceptions) — deferred to 2027-03-15.

## Consequences
- Projects that grep for `RESULT: PASS` exactly will see `RESULT: PASS (N skipped: …)` when tools are missing.
- `GR_REQUIRE` is empty by default: behavior only changes where a project sets it. This repo requires
  `shellcheck` in CI.
- Solo maintainers cannot mark L3 as approved; they keep it pending or find a second reviewer (ADR 0004 adds a recorded
  solo acceptance as a third state; it is still not an approval).
