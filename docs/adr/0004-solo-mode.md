# ADR 0004 — Solo mode: recorded risk acceptance when nobody else can review

Date: 2026-12-20 · Status: option A chosen by the owner (suporterfid); no independent review · Level: L3

## Context
L2 and L3 ask for a human reviewer who is not the author. A solo founder or maintainer has none, so the rule offered two bad
exits: tick a box that is not true, or stay "pending" forever. A rule nobody can meet gets ignored, and then protects nothing.

## Options
| Option | Honest | Usable alone | Protects customers | Reversible |
| --- | --- | --- | --- | --- |
| A. Declared solo mode: the owner records a risk acceptance; outside reviewer for changes that can harm others | yes | yes | yes, by rule | yes |
| B. Keep L3 pending until a second person exists (third audit's advice) | yes | no: blocks every release | yes | yes |
| C. Count a second AI review as the human review | no | yes | no | yes |

## Decision
Option A. `Review mode: team` is the default and applies when the line is missing. In solo mode the owner fills in risk, what was
not verified, rollback and a date to look again. It is called "solo accepted, no independent review", never "approved". The agent
may draft the text but never ticks the box, and switches the mode only when the owner asks. The mode that counts is the one on
`main` before the PR; switching is its own L3 PR. User login and access control, payments, personal data and irreversible production changes must not reach real customers before an outside person reviews them, even with a solo acceptance.

This repo: the owner asked for solo mode here on 2026-12-20, in the PR that creates it (there was no earlier mode to use).
People who install the kit are protected by pinned versions and by release notes that say no independent review happened.

## Consequences
- This relaxes ADR 0002 and the third audit's advice for solo projects, and does not replace separation of duties.
- The mode and the boxes are policy: no script or CI check enforces them. `check.sh` only prints a reminder.
- ADR 0002, 0003 and 0004 share one status: no independent review. A solo acceptance, if the owner gives one, is in PR 8.
- When a second person joins: switch to `team`, require one approval, and review the open solo acceptances.
