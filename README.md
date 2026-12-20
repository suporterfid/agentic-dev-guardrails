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

## Install in a project

```bash
git clone --depth 1 --branch v1.2.0 https://github.com/suporterfid/agentic-dev-guardrails.git /tmp/adg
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
scripts/gr/sync.sh https://github.com/suporterfid/agentic-dev-guardrails.git#v1.2.0 .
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

## Contributing and security

See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md). Changes to rules must keep `token-budget.sh` green.

## License

Apache License 2.0. See [LICENSE](LICENSE), [NOTICE](NOTICE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Copies and forks must keep the license and NOTICE and mark changed files. The license grants no rights to the authors' names or trademarks.
