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
may draft the text but never ticks the box or changes the mode. User login and access control, payments, personal data and
irreversible production changes that reach real customers still need an outside reviewer.

## Consequences
- This relaxes ADR 0002 and the third audit's advice for solo projects, and does not replace separation of duties.
- The mode and the boxes are policy: no script or CI check enforces them.
- When a second person joins: switch to `team`, require one approval, and review the open solo acceptances.
