## Summary
<!-- 1–3 lines: what and why. Link spec, ADR, issue. -->

Level: L1 / L2 / L3 · Spec: · ADR: · Issue:

## L1 — every PR
- [ ] `scripts/gr/check.sh` → paste the summary (SKIP and N/A lines) and the RESULT line; "PASS" means "passed what ran":
- [ ] I read the whole diff; it contains only the requested change (R8)
- [ ] Session logged in `brain/sessions/` (R10)

## L2 — standard (plus L1)
- [ ] Each acceptance criterion has a test; bug fixes have a regression test
- [ ] `gr-security` S1–S9 answered; open items fixed
- [ ] No secrets or real customer data in code, tests or logs (R2, R6)
- [ ] Docs and `.env.example` updated if behavior or config changed
- [ ] UI changed: `gr-ux` U1–U10 met; `ds-lint` clean; screenshots (loading, empty, error, 360 px) attached — or "UX: n/a"
- [ ] Brain entries and `brain/INDEX.md` updated
- [ ] Fresh-context AI review (`gr-review`) done; findings resolved — advisory, not approval
- [ ] Human reviewer assigned (not the author)

## L3 — critical (plus L2)
- [ ] Option approved by a senior who is not the author and recorded in `docs/adr/`
- [ ] Privacy triage recorded; `gr-privacy` P1–P7 met if personal data is involved
- [ ] Permission and tenant-isolation tests
- [ ] Design-system change: ADR approved, `docs/design/design-system.md` updated, contrast checked for every theme
- [ ] Rollback plan:
- [ ] Senior approval before merge, by someone who is not the author — or "L3 pending independent review" (solo: keep as draft, do not merge to production)

## Final state
State: done / delegated / deferred (date) / dropped · Out of scope: · Next step:
