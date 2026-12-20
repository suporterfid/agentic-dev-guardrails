# Changelog

## Unreleased

## 1.3.0 — 2026-12-20
Release status: L3 changes with **no independent human review** (one maintainer, solo mode; see ADR 0002–0004).

Windows support (ADR 0003) and third audit (base 8bec9ae):
- Native Windows works with Git Bash: `.gitattributes` forces LF here and for managed files in target projects; sync.sh converts CRLF and writes the same manifest on every OS; only the kit's own skills are in the baseline, not every `gr-*` file; a `windows` workflow tests it (source repo only).
- `.claude/skills/gr-*` are copies instead of links, also on Linux and macOS, and are part of the drift baseline. **Syncing with the 1.3.0 script replaces existing links.** Update with the script of the new kit (README, Update): the old script in your project skips these steps.
- CI and check.sh call scripts with `bash`; on Windows, sync.sh tells you to stage the executable bit.
- Claude Code denies the PowerShell tool, which `Bash(...)` rules do not cover. Existing installs: copy the rule by hand.
- `GR_STRICT=1` with no project test or lint step now prints `RESULT: FAIL` and the reason (it printed PASS and exited 1).
- The CI job warns when `.gr/checks.sh` is missing, because the application's tests did not run.
- README and PT-BR guide: TL;DR (README), opening for each audience, a copy-paste practice block that a test runs, how to review new files, Windows section, files to migrate by hand, a tag check that fails when the tag is missing. CONTRIBUTING has a release checklist.
- Solo mode for projects with one person (ADR 0004): `Review mode: solo` in AGENTS.md lets the owner record a risk acceptance in the PR instead of a review that cannot happen; it is never called approval, only a person ticks it, and login, payments, personal data and irreversible production changes still need an outside reviewer before they reach customers. `check.sh` prints a reminder in solo mode. The default is `team`. Existing installs: copy the new PR template lines by hand.
- New recipe for read-only external context: docs/guide/external-context.md.

Second audit (base 1e22121):
- sync.sh `--dry-run` no longer creates a missing target folder (tests for missing absolute and relative targets).
- check.sh: RESULT names skipped steps (`RESULT: PASS (2 skipped: secrets, trivy)`); new `N/A` state for steps not configured (ds-lint without `.gr/ds.conf`, missing npm scripts); `GR_REQUIRE="<steps>"` fails the run unless each named step ran (skipped, N/A, left out by `--quick` or misspelled all fail). CI passes the repository variable `GR_REQUIRE` and fails when it is set without `.gr/checks.sh`. **Scripts that match `RESULT: PASS` exactly may need `RESULT: PASS*`.**
- AI review is advisory: `gr-review` ends with `Verdict: no blocking findings | changes required`; R1 says agents never approve, merge, grant exceptions or change protection; L3 with no independent reviewer stays "pending independent review" (gr-finish, PR template, PT-BR guide). Seeded PR templates are not overwritten: copy the new lines by hand.
- README: two install paths (guided / existing project), tested-platform matrix, "Who watches the watcher?" (what the checks do not prove, install checklist), optional read-only external context; install pins v1.3.0.
- CODEOWNERS (source repo) covers README, CONTRIBUTING, SECURITY, docs/guide and docs/adr. brain-required documents that the `no-brain` label is a maintainer's exception (policy, not enforced).
- ADR 0002 records these choices and defers the trusted gate and the canonical external brain.

## 1.2.x fixes (first audit, released in 1.3.0)
- PT-BR guide: golden rules show the matching agent rule (R1–R10) and add rule 13 (R8); skills list includes gr-ux; permission table matches the shipped configs; main protection = PR + green CI (plus approval when the team has more than one person); two new security questions. gr-security adds S8 (insecure design, A06) and S9 (integrity, A08); OWASP mapping per item.
- ds-lint counts each hard-coded value (not lines), also flags named colors, rem/em font sizes, JS `fontSize`, px/rem spacing; `TOKEN_PATHS` now matches the file path only. **May raise the count in existing projects.** token-budget counts each skill once across `.agents/skills` and `.claude/skills` (`GR_SKILLS_TWICE=1` for tools that load both) and uses characters, not bytes.
- Portability: sync/drift-check fall back to `shasum -a 256` when GNU `sha256sum` is missing (macOS); the manifest is built NUL-safe, so file names with spaces work.
- AGENTS task flow: step 5 requires a branch (never main); the fresh-context review is part of step 7 (`gr-finish`) instead of a repeated step 8.
- brain-lint checks values inside the frontmatter only: status (active, done, delegated, deferred, dropped, superseded), YYYY-MM-DD date, summary ≤120, known type in its folder, unique id; warns above 40 lines. **May fail existing brains with other values — fix the entries.** new-entry/log-session reject multi-line input. Seeded brain/INDEX.md gets today's date.
- Permissions: Claude denies reading/editing `.env*` in any folder, `*.key`, SSH keys and more push-to-main/force forms, and asks before npx/pnpm/yarn/bun/uv/cargo/go/gem installs and edits to CI/permission files. OpenCode denies reading/editing secret files and asks before editing CI/permission files. Existing installs: copy the new rules by hand (seeded files are never overwritten).
- Project seeds (TASKS.md, brain/INDEX.md, AGENTS project section, empty brain/docs folders) now come from `templates/project/`, so this repo's own brain, tasks and ADRs never reach target projects.
- Dogfooding: this repo fills its brain/INDEX, AGENTS project section and TASKS, has a `.claude/skills` mirror, ADR 0001 and an audit lesson.
- sync.sh: `--dry-run`, refuses a dirty git target (`GR_ALLOW_DIRTY=1` to override), rejects arguments starting with `-`, validates URL scheme and ref, uses `--` before the clone URL, installs `.gr/LICENSE`, `.gr/NOTICE`, `.gr/THIRD_PARTY_NOTICES.md`.
- CI: actions/checkout pinned by SHA (v6.1.0), `persist-credentials: false`, job timeout; Trivy 0.77.0 pinned by digest and mounted read-only.
- check.sh prints `RESULT: PASS (partial)` when no project test/lint step ran; `GR_STRICT=1` makes it fail. Dependency audits alone do not count as a project step.
- Drift baseline now covers `.claude/settings.json` and `opencode.json`; re-run sync.sh to re-baseline intentional changes.
- New `.gr/CODEOWNERS.example` (managed); source repo has `.github/CODEOWNERS`. Guardrail changes are now L3 (AGENTS.md, guide).
- Script test suite in `tests/gr/` (plain bash, fake data): `tests/gr/run.sh`. Source repo now has `.gr/checks.sh` (syntax, shellcheck, tests), so CI runs them on every PR.
- CONTRIBUTING: replaced the broken `bash -n scripts/gr/*.sh` with `scripts/gr/check.sh`.
- brain-lint prints only file:line for possible secrets/CPF (no longer echoes the matched text into CI logs).
- sync.sh adds `.env`, `.env.*` (except `.env.example`), `*.pem`, `*.key` and `secrets/` to the target .gitignore.
- sync.sh no longer glues the first appended pattern to a .gitignore without a final newline.
- New regression test: `tests/gr/secret-fixes.test.sh` (fake data, temp dir).

## 1.2.0 — 2026-12-20
- Renamed to agentic-dev-guardrails; published at github.com/suporterfid/agentic-dev-guardrails.
- README: positioning, what the project is not, compatibility status, enforcement map per rule, roadmap.
- New drift-check.sh with a checksum baseline written by sync.sh; added to CI.
- gr-security: package-hallucination (slopsquatting) check; Project CodeGuard as optional companion.
- gr-intake: writes specs in Spec Kit / OpenSpec format when the project already uses them.
- Added NOTICE, THIRD_PARTY_NOTICES.md, CONTRIBUTING.md (license policy), SECURITY.md.
- Added the Portuguese human guide at docs/guide/guia-pt-BR.md.

## 1.1.0 — 2026-12-20
- New skill gr-ux: UX rules U1–U10 (states, WCAG 2.2 AA, responsive, forms, copy, locale, privacy in UI)
  and design-system setup guide (tokens, components, patterns, white-label theming).
- New script ds-lint.sh: flags hard-coded colors, px font sizes and arbitrary Tailwind values (opt-in via .gr/ds.conf).
- Seeded docs/design/design-system.md; spec template gains a UX section.
- Design-system changes are L3; review, finish, PR template and CI include UX checks.

## 1.0.0 — 2026-12-20
- Core rules R1–R10, task levels L1–L3 and task flow in AGENTS.md (managed block).
- Skills: gr-intake, gr-testing, gr-security, gr-privacy, gr-brain, gr-finish, gr-review.
- Scripts: check, brain-find, brain-lint, new-entry, log-session, token-budget, brain-required, sync.
- Configs: Claude Code settings + SessionStart hook, opencode.json, PR template, CI workflow.
