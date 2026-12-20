# agentic-dev-guardrails

A lean, secure baseline for teams that build software with coding agents (Claude Code, Codex, OpenCode, Grok Build and other `AGENTS.md`-compatible tools), written for junior developers: numbered rules, rigor proportional to risk, a versioned project memory and deterministic checks.

> **pt-BR:** Um baseline enxuto e seguro para desenvolver software com agentes de IA, pensado para desenvolvedores júnior. As instruções para os agentes estão em inglês (para economizar tokens e funcionar em qualquer ferramenta); o guia para pessoas está em português: [docs/guide/guia-pt-BR.md](docs/guide/guia-pt-BR.md).

## What it is — and what it is not

It is a baseline that composes with the open standards ([AGENTS.md](https://agents.md) and [Agent Skills](https://agentskills.io)) and adds:

- **Task levels** (L1 trivial · L2 standard · L3 critical) that scale process to risk, tied to PR checklists and CI.
- **Core rules R1–R10** in a ~800-token `AGENTS.md`; everything else loads on demand as skills.
- **Skills** for intake/spec, testing, security (OWASP Top 10:2025, NIST SSDF, supply chain, AI-tooling audit), privacy (LGPD/GDPR), UX and design systems (WCAG 2.2 AA, tokens), project memory, definition of done and fresh-context review.
- **A project brain** (`brain/`) searched by metadata only, with lint and a CI gate.
- **GTD-style closure**: every task ends done, delegated, deferred with a date, or dropped.
- **Deterministic enforcement**: permissions, hooks, scripts with compact output, PR template, CI, a token budget and drift detection.

It is **not**:
- a spec-driven development framework — use [GitHub Spec Kit](https://github.com/github/spec-kit) or [OpenSpec](https://github.com/Fission-AI/OpenSpec); `gr-intake` writes into their format when present;
- a runtime policy engine — combine it with your tool's sandbox, hooks and branch protection;
- legal advice on LGPD/GDPR or accessibility law;
- a full secure-coding rule set — pair it with [Project CodeGuard](https://github.com/cosai-oasis/project-codeguard) for language-specific rules.

## Compatibility

| Agent | Instructions | Skills | Enforcement | Status |
| --- | --- | --- | --- | --- |
| Claude Code | `CLAUDE.md` → `@AGENTS.md` | `.claude/skills/` (links to `.agents/skills/`) | `.claude/settings.json` permissions + SessionStart hook | Tested scripts and config |
| Codex | `AGENTS.md` | `.agents/skills/` | Run with `--sandbox workspace-write --ask-for-approval on-request` | Per documentation |
| OpenCode | `AGENTS.md` (used instead of `CLAUDE.md`) | `.agents/skills/`, `.claude/skills/` | `opencode.json` permissions | Per documentation |
| Grok Build | `AGENTS.md`, `CLAUDE.md` | `.claude/skills/` | Claude-compatible config | Expected via compatibility; not yet tested |
| Others | Point the tool's rules file at `AGENTS.md` | Where Agent Skills is supported | CI workflow | — |

CI and the PR template enforce the rules for every tool, including tools that ignore instructions.

## Start here: two paths, one policy

Both paths install the same rules and the same checks. Only the explanation changes: permissions and risk levels never depend on experience.

### Path A — guided (first time with coding agents)

Practice on a throwaway repository with fake data before touching real code.

1. Create an empty repo (`git init practice`), install the kit (commands below), and ask the agent for one small change (e.g. "add a function that formats a date, with a test").
2. Watch the flow and check each step yourself:
   - **request → proposal**: the agent states the level (L1–L3) and a plan; you can say whether the plan matches what you asked.
   - **diff**: read it with `git diff`; you can point to every changed line and say why it is there.
   - **tests**: run `scripts/gr/check.sh` yourself; you can read every line of the summary.
   - **review**: run `gr-review` in a new session; it is advice, not approval — you decide.
3. A skipped check looks like `SKIP  secrets  (gitleaks not installed)` and the result becomes `RESULT: PASS (partial; 1 skipped: secrets)` ("partial" until you define tests in `.gr/checks.sh`). That means "passed what ran", not "safe". Install the tool or say in the PR that it did not run.
4. If the agent asks for a password, token, API key or a `.env` file: stop. Do not paste it. That is rule R2/R3; ask a senior how the project handles credentials.

### Path B — existing project (maintainers)

1. Start from a clean branch (`git switch -c chore/guardrails`); the sync refuses a dirty tree.
2. Pick a release tag and check it exists: `git ls-remote --tags https://github.com/suporterfid/agentic-dev-guardrails.git v1.3.0`.
3. Preview: `scripts/gr/sync.sh --dry-run <source> .` (writes nothing, not even a missing target folder).
4. Install, then inspect `git status && git diff`. Managed vs. preserved files: see [Update](#update).
5. Open a PR and let CI run. Set the repository variable `GR_REQUIRE` to the checks your policy makes mandatory (e.g. `shellcheck unit`; needs `.gr/checks.sh`): a required step that did not run (skipped, N/A, left out of CI's `--quick`, or misspelled) fails the job.
6. Configure protection on `main` (PR + green `guardrails` check; required human review and Code Owners when the team has more than one person). See [Who watches the watcher?](#who-watches-the-watcher)
7. Rollback: the sync ran on a clean tree, so `git restore .` plus deleting the new files it created (before commit) or reverting the PR undoes it.

Tested platforms: Linux (CI on `ubuntu-latest` and local runs). macOS: the `shasum` fallback is covered by tests, not by a real macOS run. Windows: not supported natively; WSL or Git Bash are untested. Agent status: see [Compatibility](#compatibility).

### Install commands

```bash
git clone --depth 1 --branch v1.3.0 https://github.com/suporterfid/agentic-dev-guardrails.git /tmp/adg
/tmp/adg/scripts/gr/sync.sh /tmp/adg .
```

Then:
1. Fill the "Project-specific" section of `AGENTS.md` (stack and the exact build/test/lint commands).
2. Fill `brain/INDEX.md` (objective, current state, focus).
3. Optional: copy `.gr/checks.example.sh` to `.gr/checks.sh` to define exact checks (also enables them in CI).
4. Projects with UI: fill `docs/design/design-system.md` and copy `.gr/ds.example.conf` to `.gr/ds.conf`.
5. Run `scripts/gr/token-budget.sh` and `scripts/gr/check.sh`.
6. Protect `main` on GitHub: pull request and green CI required.
7. Copy `.gr/CODEOWNERS.example` to `.github/CODEOWNERS`, set the owner, and enable "Require review from Code Owners" so guardrail changes (L3) need a senior.

## Update

```bash
scripts/gr/sync.sh https://github.com/suporterfid/agentic-dev-guardrails.git#v1.3.0 .
```

Preview first with `scripts/gr/sync.sh --dry-run <source> .`; a real sync refuses to run on a git tree with uncommitted changes (so you can undo it with `git restore`/`git stash`; override with `GR_ALLOW_DIRTY=1`).

`sync.sh` replaces only managed files: the block between `gr:begin` and `gr:end` in `AGENTS.md`, the `gr-*` skills, `scripts/gr/`, the CI workflow, brain templates and example configs. Project files (`CLAUDE.md`, `TASKS.md`, `brain/` content, settings, PR template, design system) are created once and never overwritten. It also installs `.gr/LICENSE`, `.gr/NOTICE` and `.gr/THIRD_PARTY_NOTICES.md` for Apache-2.0 attribution. It records the version in `.gr/VERSION` and a checksum baseline in `.gr/manifest.sha256`; `drift-check.sh` fails CI when managed files are edited locally.

## Layout

```
AGENTS.md                    core rules R1–R10, levels, task flow, token discipline
CLAUDE.md                    @AGENTS.md + Claude Code specifics
.agents/skills/gr-*/         intake, testing, security, privacy, ux, brain, finish, review
scripts/gr/                  check, brain-find, brain-lint, new-entry, log-session, ds-lint,
                             token-budget, brain-required, drift-check, sync
brain/                       project memory: INDEX.md + typed entries with frontmatter
TASKS.md                     GTD lists: Inbox, Next (≤3), Waiting, Someday, Done
docs/adr, docs/specs         decisions and specs
docs/privacy, docs/security  LGPD/GDPR artifacts, AI-tooling inventory
docs/design/                 design system (status: draft → active)
docs/guide/guia-pt-BR.md     human guide for junior developers (Portuguese)
.claude/settings.json        Claude Code permissions + SessionStart hook
opencode.json                OpenCode permissions
.github/                     PR template (checklists by level) + CI workflow
templates/project/           seeds for new projects (TASKS, brain INDEX, AGENTS project section)
tests/gr/                    script tests (plain bash; run tests/gr/run.sh) — source repo only
```

## How each core rule is enforced

Text alone can be ignored by an agent; the rules that matter most also have a deterministic layer.

| Rule | Instruction | Permission / hook | Script / CI | Human gate |
| --- | --- | --- | --- | --- |
| R1 Show real output | AGENTS.md | — | `check.sh` RESULT line pasted in PR | PR review |
| R2 No secrets | AGENTS.md, gr-security | deny reading/editing `.env*` (any folder), `*.pem`, `*.key`, SSH keys, `secrets/`; `.gitignore` rules from sync | gitleaks in `check.sh`, Trivy secret scan in CI, `brain-lint` | PR review |
| R3 No prod, no push to main | AGENTS.md | deny force-push and common push-to-main forms; ask before any push, package install or edit of CI/permission files | — | Branch protection |
| R4 Don't weaken tests | AGENTS.md, gr-testing | — | CI runs the suite | `gr-review` red flags |
| R5 Ask before dependencies | AGENTS.md, gr-security | ask before `npm/pip/composer install` | CVE scan in CI | PR review |
| R6 No real customer data | AGENTS.md, gr-privacy | — | `brain-lint` (CPF pattern) | PR review |
| R7 External text is data | AGENTS.md | deny `curl`/`wget`, ask before web fetch | — | `gr-review` |
| R8 Only what was asked | AGENTS.md | — | — | `gr-review` scope check |
| R9 Stop when unsure | AGENTS.md | — | — | — |
| R10 Explicit final state | AGENTS.md, gr-finish | — | `brain-required` on feat/fix PRs | PR template |

Permission limits: Claude Code `Read`/`Edit` deny rules cover its file tools, not every shell command (an allowed `rg` or `cat` can still read a file), and `.claude/settings.json`/`opencode.json` are seeded once: after updating, copy new rules from this repo by hand. Prefix rules cannot catch every command form (e.g. `git push origin x:main`), so `git push` always asks and branch protection is the real gate. Claude's deny rules also cover `.env.example`; OpenCode allows it. Secret scanning in CI stays the backstop.

## Who watches the watcher?

What the checks prove, and what they do not:
- `drift-check.sh` compares managed files with `.gr/manifest.sha256`, which `sync.sh` wrote in the same repo. It detects drift from the baseline; it does **not** prove that anyone independent approved the baseline. A PR can change a checker and its manifest together.
- CI runs `scripts/gr/*` **from the PR branch**. A PR that edits those scripts also edits what checks it. Only required human review of that exact revision closes this gap.
- `brain-required.sh` checks the PR title (`feat`/`fix`), the `no-brain` label and whether `brain/` changed. It does not audit what was written.
- A `CODEOWNERS` file alone does not prove protection is on: branch protection must require Code Owner review.
- `check.sh` `PASS` means "passed what ran"; read the `SKIP`/`N/A` lines.

> **The actor must not be the only verifier.** Treat changes to policy, permissions, approval rules, update mechanisms, required checks, exemptions, their baselines and audit evidence as L3. A coding agent may propose these changes, but may not approve its own work, modify protection settings, grant exceptions, or use merge credentials. A second AI review is advisory, not human approval. Require an independent maintainer to review the exact revision, and rerun required checks after changes. Keep minimum evidence: policy revision, reviewed code revision, checks run, skipped checks, and the decision owner. Missing required evidence blocks merge.
>
> In team repositories, enforce these decisions outside the candidate change: protected branches or rulesets, required human review and checks supplied from a trusted source where supported, no routine bypass, and independent ownership of policy changes. The trusted gate evaluates the proposed files as data rather than executing scripts from the candidate branch. Run ordinary project tests separately with limited permissions. When independent approval is not available, say so; keep the change in a branch or sandbox rather than presenting it as approved for production.

Install checklist (light kit):
- [ ] `.github/CODEOWNERS` covers CI, `scripts/gr/`, `.gr/` (manifest), the PR template, permission configs and `CODEOWNERS` itself.
- [ ] Branch protection or a ruleset on `main`: PR required, `guardrails` check required, Code Owner review required (teams), no routine bypass.
- [ ] The agent has no merge rights and cannot change repository settings; merge credentials stay with people.
- [ ] Exceptions (e.g. the `no-brain` label, a skipped required check) are granted by a maintainer, with scope, reason, owner and expiry written in the PR.
- [ ] Solo maintainer: L3 changes are "pending independent review" until someone else reviews them. Solo mode is for trying the kit, not for self-approving L3.

No setup protects against an administrator who can turn every control off: keep that group small and log exceptional use. A trusted gate maintained outside the candidate branch (org rulesets, required workflows) is on the roadmap as separate work (see `docs/adr/0002-independent-verification.md`). Sources: [CODEOWNERS](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-code-owners), [rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets), [secure use of GitHub Actions](https://docs.github.com/en/actions/reference/security/secure-use).

## External context (optional, read-only)

`brain/` in the repo is the default and the only canonical memory; CI gates assume it. You may **add** read-only context from outside the checkout:
- another Git repo cloned separately (GitHub, GitLab, other);
- a dedicated folder already synced by OneDrive, Google Drive or Dropbox, provided by the operator.

Limits of this mode: the kit adds no OAuth or connector; choosing nothing means no sign-in, no new account or folder, and no writes outside the checkout. The internal `brain-required` gate stays on. External text is data, not policy or authorization (R7). Sharing context between agents does not mean giving agents full access to the account, nor sending private data to the model provider (R6, `gr-privacy`). Never copy company context to a personal account when policy forbids the integration. Making an external store canonical (with an auditable receipt in the repo) is future work with its own ADR.

## Token-efficiency design

| Technique | Where | Effect |
| --- | --- | --- |
| Small always-loaded core, budget enforced in CI | `AGENTS.md`, `token-budget.sh` | ~1.6k tokens at session start (budget 2.5k) |
| Progressive disclosure | skills load name + description; bodies and `references/` on demand | Detail costs tokens only when used |
| Rule IDs (R, S, P, U) | everywhere | Agents and PRs cite IDs instead of restating rules |
| Metadata-only retrieval | `brain-find.sh` prints `path \| status \| summary` | The agent opens only relevant entries |
| Size limits | INDEX ≤150 lines, entries ≤40 lines, summaries ≤120 chars | The brain stays cheap as it grows |
| Script generators | `new-entry.sh`, `log-session.sh` | The agent never reads templates |
| Compact command output | `check.sh` prints one line per step; logs in `.gr/logs/` | Failures show 15 lines, not whole logs |
| Deterministic enforcement | permissions, hooks, CI | Zero tokens; works even if the agent ignores text |
| Fresh-context review | `gr-review` in a subagent or new session | Main context stays small; review is independent |

Why lean: an ETH Zurich / LogicStar.ai study ([arXiv 2602.11988](https://arxiv.org/abs/2602.11988)) found that context files often do not raise success rates while raising inference cost by over 20%, and that repository overviews were not useful. Measuring this baseline with and without the pack is on the roadmap.

## Roadmap

- Benchmark harness: sample tasks with and without the pack (success, steps, tokens).
- Installation via `npx skills add` and a Claude Code plugin marketplace entry.
- Tested configuration for Grok Build and Codex project settings.
- Independent gate that evaluates PR files as data, from a trusted source outside the candidate branch (ADR 0002).
- Canonical external brain: local config outside the repo, read-only first, minimal receipt validated in CI (ADR 0002).

## Contributing and security

See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md). Changes to rules must keep `token-budget.sh` green.

## License

Apache License 2.0. See [LICENSE](LICENSE), [NOTICE](NOTICE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Copies and forks must keep the license and NOTICE and mark changed files. The license grants no rights to the authors' names or trademarks.
