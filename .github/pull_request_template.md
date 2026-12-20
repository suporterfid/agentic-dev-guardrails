## Summary
<!-- 1–3 lines: what and why. Link spec, ADR, issue. -->

Level: L1 / L2 / L3 · Spec: · ADR: · Issue:

## L1 — every PR
- [ ] `scripts/gr/check.sh` → paste the summary (SKIP and N/A lines) and the RESULT line; "PASS" means "passed what ran":
- [ ] A person (never the agent) read the whole diff of the last commit; it contains only the requested change (R8)
- [ ] Session logged in `brain/sessions/` (R10)

## L2 — standard (plus L1)
- [ ] Each acceptance criterion has a test; bug fixes have a regression test
- [ ] `gr-security` S1–S9 answered; open items fixed
- [ ] No secrets or real customer data in code, tests or logs (R2, R6)
- [ ] Docs and `.env.example` updated if behavior or config changed
- [ ] UI changed: `gr-ux` U1–U10 met; `ds-lint` clean; screenshots (loading, empty, error, 360 px) attached — or "UX: n/a"
- [ ] Brain entries and `brain/INDEX.md` updated
- [ ] Fresh-context AI review (`gr-review`) done; findings resolved — advisory, not approval
- [ ] Human review, one of these (a person ticks them, never the agent):
  - [ ] Reviewer who is not the author: @
  - [ ] Solo mode (`Review mode: solo` in AGENTS.md): I, the owner, read the diff again at another time, on (date): . **No independent review happened.**

## L3 — critical (plus L2)
- [ ] Option approved by a senior who is not the author (solo mode: chosen by the owner) and recorded in `docs/adr/`
- [ ] Privacy triage recorded; `gr-privacy` P1–P7 met if personal data is involved
- [ ] Permission and tenant-isolation tests
- [ ] Design-system change: ADR approved, `docs/design/design-system.md` updated, contrast checked for every theme
- [ ] Rollback plan:
- [ ] Decision before merge, one of these (a person ticks them, never the agent); none → "L3 pending independent review", keep as draft:
  - [ ] Approved by a senior who is not the author: @
  - [ ] Solo mode: I accept the risk as owner, filled in below. **No independent review happened; this is not approval.**
    User login and access control, payments, personal data and irreversible production changes must not reach real customers before an outside person reviews them, even with a solo acceptance.

Solo acceptance (L3, solo mode only) — Owner: · Risk accepted: · Not verified: · Rollback: · Look again by (date, also in TASKS.md):

## Final state
State: done / delegated / deferred (date) / dropped · Out of scope: · Next step:
