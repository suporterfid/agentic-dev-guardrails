# Tasks

Every item starts with a verb and ends as done, delegated, deferred (with date) or dropped (R10).

## Inbox
<!-- capture everything here first -->

## Next (max 3 in progress)
- [ ] Enable "Require review from Code Owners" and required CI on main (owner: suporterfid)
- [ ] Harden permission configs: nested `.env`, `*.key`/`id_rsa` denies, `git push` variants to main, ask for npx/pnpm/yarn/uv/cargo/go get; OpenCode edit/read limits (audit item 5)
- [ ] Validate brain frontmatter values and reject newlines in new-entry/log-session input (audit items 12, 13)

## Waiting

## Someday
- [ ] Add "create a branch" to the task flow; remove the review repeated in step 8 (audit item 11) — deferred to 2027-01-15
- [ ] Improve ds-lint/token-budget accuracy (audit item 14) — deferred to 2027-01-15
- [ ] Align PT-BR guide numbering with R1–R10 and add gr-ux; review OWASP mapping (audit item 16) — deferred to 2027-01-15
- [ ] Portability: no GNU-only sha256sum, NUL-safe manifest (audit item 18) — deferred to 2027-01-15
- [ ] Confirm private vulnerability reporting is enabled; set repo description/topics — deferred to 2027-01-15

## Done (last 10)
- [x] 2026-12-20 Audit steps 1–7 (tag, secret redaction, tests, partial PASS, CODEOWNERS, pinned CI, safer sync, dogfooding)
