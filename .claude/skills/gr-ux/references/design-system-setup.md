# Defining or changing the design system (L3)

Follow `gr-intake` for L3: options, senior approval, ADR.

1. Inventory what exists: `GR_DS_LIST=1 scripts/gr/ds-lint.sh` lists hard-coded colors and sizes; group duplicates.
2. Choose the base (options table in the ADR):
   | Option | When |
   | --- | --- |
   | Adopt a library (e.g. shadcn/ui + Tailwind, MUI, Bootstrap) | Small team, fast MVP, standard look |
   | Library + custom theme | Brand identity, white-label, multi-tenant themes |
   | Fully custom | Strong brand needs and a team to maintain it |
3. Tokens as code, one source (CSS variables, Tailwind theme or `tokens.json`):
   - Color roles, not raw colors: primary, secondary, surface, background, text, text-muted, border,
     success, warning, danger, info, focus — light and dark if needed. Check contrast for every text/background pair.
   - Type scale (≤7 sizes), font families, weights, line heights.
   - Spacing scale on a 4 px base; radius; shadow/elevation; breakpoints; z-index; motion durations.
4. Components: list each with variants, states (default, hover, focus, active, disabled, loading, error) and a11y notes.
5. Patterns: forms, tables and lists, empty states, navigation, notifications/toasts, confirmation dialogs.
6. Content: voice and tone, error message pattern, glossary of product terms.
7. White-label / multi-tenant: tenant themes override tokens only (colors, logo, fonts), never components or behavior;
   validate contrast for every tenant theme.
8. Document in `docs/design/design-system.md`, set `status: active`, set `.gr/ds.conf` paths, record the ADR.
9. Governance: changes to tokens or base components go through PR + visual review (Storybook or screenshots); version them.
