# ADR 0001 — Hardening after the 2026-12-20 audit

Date: 2026-12-20 · Status: accepted (requested by the owner: "implement steps 3 to 7") · Level: L3

## Context
The audit found untested enforcement scripts, a false PASS, unpinned CI, a destructive sync and permission configs outside the drift check.

## Decisions (option chosen · alternative rejected)
1. Tests in plain bash under `tests/gr/` · bats (new dependency, R5).
2. `check.sh` prints `PASS (partial)` and exits 0 when no project step ran; `GR_STRICT=1` fails · failing by default (would break every existing install on update).
3. Drift baseline includes `.claude/settings.json` and `opencode.json` at their current content; intentional changes are re-baselined by re-running sync · overwriting them on update (would erase project customizations).
4. CODEOWNERS shipped as `.gr/CODEOWNERS.example`, not installed · installing it (owner is unknown per project).
5. Actions pinned by commit SHA, Trivy by digest (0.77.0; 0.69.4–0.69.6 were compromised) · tags (mutable).
6. Sync safety via clean-tree check + `--dry-run` instead of a rollback mechanism · transactional rollback (more code; git already provides undo when the tree is clean).
7. Project seeds moved to `templates/project/` so this repo can use its own brain without leaking it to targets.

## Consequences
- Updating changes `RESULT: PASS` to `PASS (partial)` for projects without `.gr/checks.sh`.
- A PR that weakens permission configs now fails drift-check unless it also re-baselines the manifest; CODEOWNERS on `/.gr/` makes that visible to a senior once branch protection requires it.
