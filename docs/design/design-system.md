---
status: draft
summary: Design system - tokens, components, patterns, content rules. Read by skill gr-ux.
---
# Design system

Status `draft` until a senior approves it (ADR). Keep this file short: link to code, don't copy it.

## Tokens (source of truth: <path to CSS variables / Tailwind theme / tokens.json>)
- Color roles: primary · secondary · surface · background · text · text-muted · border · success · warning · danger · info · focus
- Type scale: <sizes> · Fonts: <families>
- Spacing (4 px base): <scale> · Radius: <values> · Shadows: <values>
- Breakpoints: <values> · Motion: <durations>

## Components (source: <path or library>)
| Component | Variants | Notes (a11y, usage) |
| --- | --- | --- |
| Button | primary, secondary, danger, ghost | Loading state blocks double submit |

## Patterns
- Forms: <link> · Tables: <link> · Empty states: <link> · Notifications: <link> · Confirm dialogs: <link>

## Content
- Voice: <plain, friendly, direct> · Product language: <pt-BR>
- Error pattern: "<what happened>. <what to do>."
- Glossary: <term> = <meaning>

## Theming (white-label / multi-tenant)
- Tenants override tokens only (colors, logo, fonts); contrast checked per theme.
