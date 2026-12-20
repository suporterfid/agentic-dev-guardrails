---
name: gr-ux
description: UX requirements and design-system rules for any user-facing change - screens, forms, flows, components, copy, emails, UI states, accessibility. Use when a task creates or changes UI, or when the project has no design system yet.
---
# UX and design system

Only for changes a user sees or interacts with. Otherwise write `UX: n/a` in the spec and skip.

1. Design system: read `docs/design/design-system.md` (tokens, components, patterns, glossary).
   - `status: draft` or missing → continue with U1–U10 using existing styles, and flag it in the report.
   - Creating or changing the design system itself (tokens, base components, theme) is L3:
     read `references/design-system-setup.md` now.
2. UX requirements go in the spec's `UX` section (user goal, main flow, states, copy, a11y, breakpoints).
   Unknown → ask through `gr-intake`.
3. Build with these rules:
   - U1 Reuse existing components. No fit → ask before creating one; then document it.
   - U2 Only design tokens for color, type, spacing, radius, shadow, motion. No hard-coded values (`scripts/gr/ds-lint.sh`).
   - U3 Every view handles loading, empty, error, success and no-permission states.
   - U4 Accessibility WCAG 2.2 AA: keyboard reachable with visible focus · labelled inputs · contrast ≥4.5:1 text, ≥3:1 large text and UI ·
     never color alone · alt text · targets ≥24×24 px (44 recommended on touch) · honors reduced motion.
   - U5 Responsive: works at 360 px wide and on desktop, no horizontal scroll, usable at 200% text zoom.
   - U6 Forms: validate inline next to the field · keep input on error · confirm destructive actions · block double submit.
   - U7 Copy: plain language in the product's language · errors say what happened and what to do · no internal codes (S6) · terms from the glossary.
   - U8 Feedback: visible response to every action; skeleton/spinner when >1 s; no layout shift.
   - U9 Locale: no hard-coded strings when the project uses i18n; dates, numbers and currency per locale (pt-BR: R$ 1.234,56).
   - U10 Privacy: show only needed personal data, masked where possible (P2); never personal data in URLs.
4. Verify: `scripts/gr/ds-lint.sh` · keyboard-only pass · check at 360 px · a11y tool if configured in `.gr/checks.sh` ·
   attach screenshots of the key states to the PR.

Output: only the U-items that need action, with file:line and the fix.
Legal and standard references: `references/accessibility-refs.md` (seniors).
