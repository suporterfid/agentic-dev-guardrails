# Contributing

Thanks for helping improve agentic-dev-guardrails. Issues and pull requests are welcome in English or Portuguese.

## Principles

- **Lean first.** The always-loaded core (`AGENTS.md`, skill descriptions, `brain/INDEX.md`) must stay within `scripts/gr/token-budget.sh`. Put detail in a skill body or `references/`.
- **Deterministic over textual.** If a rule matters, add a permission, hook, script or CI check next to the instruction.
- **Plain language.** The target reader is a junior developer and an agent with no context.
- **One fact, one home.** Do not duplicate rules across files; reference rule IDs (R, S, P, U).

## Making a change

1. Open an issue describing the problem and the proposed rule or script.
2. Change the files; run `scripts/gr/check.sh` (syntax check, shellcheck, `tests/gr/run.sh`, brain-lint) and `scripts/gr/token-budget.sh`.
3. Add or update a test in `tests/gr/` for every behavior you change (plain bash, fake data, temp dirs). `tests/gr/sync.test.sh` covers install, idempotency and drift.
4. Update `CHANGELOG.md` and, for releases, `VERSION` (semantic versioning: rule changes that alter behavior are minor or major).
5. Changed a skill? Edit `.agents/skills/`, then refresh the copies: `rm -r .claude/skills/gr-* && cp -R .agents/skills/gr-* .claude/skills/` (a test compares them).
6. Keep the Portuguese guide (`docs/guide/guia-pt-BR.md`) consistent with any rule you change.

## Release checklist (maintainer)

1. `VERSION`, `CHANGELOG.md`, the README and guide install commands name the same version; the PR is merged by a person with CI green.
2. The independent human review of that exact revision is recorded, or the release notes say it did not happen (pending, or solo acceptance by the owner in the PR; ADR 0004).
3. Tag the merge commit (`git tag -a vX.Y.Z <commit>`), push the tag, then confirm it is public:
   `git ls-remote --exit-code --tags https://github.com/suporterfid/agentic-dev-guardrails.git refs/tags/vX.Y.Z`.
4. Run the README install and an update from the previous version, both from the public URL, in empty folders.

## Licensing of contributions

By contributing, you agree that your contribution is licensed under the Apache License 2.0.

Third-party material may be added only under licenses compatible with Apache-2.0 (for example MIT, BSD, Apache-2.0), keeping its copyright notice and listing it in `THIRD_PARTY_NOTICES.md`.

Do **not** add material under share-alike or non-commercial terms (for example CC-BY-SA, GPL, AGPL, Commons Clause, CC-NC), and do not use other projects' trademarks in names.
