---
name: gr-brain
description: Read and update the project brain (brain/) - the memory for goals, milestones, decisions, requests, tasks, bugs, deliveries and lessons. Use at task start to load only the relevant context and at task end to record outcomes.
---
# Project brain

One fact, one home. The brain summarizes and links; it never copies.

| Fact | Lives in | Brain holds |
| --- | --- | --- |
| Task list | TASKS.md or issue tracker | Context for non-trivial tasks + link |
| Bugs | Issue tracker | Root cause + lesson + link |
| Technical decisions | docs/adr/ | One-line summary + link |
| Feature behavior | docs/specs/ | Link + status |
| Goals, milestones | brain/context/, brain/milestones/ | Full content |
| Current state, focus | brain/INDEX.md (≤150 lines) | Full content |
| Session log | brain/sessions/YYYY-MM-DD.md | 3–5 lines per session |

Code and ADRs win over the brain; if they disagree, fix the brain.

Read (start of task)
1. `scripts/gr/brain-find.sh <module> <topic> <id>` → prints `path | status | summary` only.
2. Open only entries whose summary is relevant. Never read the whole folder.

Write (end of task, same PR)
1. New entry: `scripts/gr/new-entry.sh <type> <slug> "<one-line summary>"`, then fill Context / Outcome / Next (≤40 lines).
   Types: goal task bug decision milestone delivery request lesson.
2. Update affected entries' `status` (active · done · delegated · deferred · dropped · superseded) and INDEX.md "Current state" / "Active entries".
3. Log: `scripts/gr/log-session.sh "<what changed>" "<state + next step>"`.
4. Run `scripts/gr/brain-lint.sh`.

Never store secrets or personal data (R2, gr-privacy). Weekly review: archive done items, merge duplicates, keep INDEX.md ≤150 lines.
