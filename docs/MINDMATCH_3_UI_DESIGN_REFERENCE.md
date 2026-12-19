# MINDMATCH 3.0 — UI design reference

Editable visual reference: [MINDMATCH 3.0 — Mobile UI Design Specification](https://www.canva.com/d/bmgxgLG8aYHnX3c)

Canva editor: https://www.canva.com/d/FUw56hfY-9ongt8

## Purpose

The eight-page presentation is a visual direction and screen-hierarchy reference for implementation. It is not production UI code, a final asset export, or evidence that every screen is implemented. Product behavior and real app state remain authoritative.

## Visual tokens

| Token | Value |
|---|---|
| Void | `#090817` |
| Surface | `#14112A` |
| Raised | `#201A3B` |
| Violet | `#7957FF` |
| Lilac | `#B8A5FF` |
| Magenta | `#F45BCB` |
| Cyan | `#53DDF2` |
| Gold | `#F5C76A` |
| Success | `#62D6A4` |
| Border | `#39314F` |
| Primary text | `#F7F4FF` |
| Secondary text | `#B9B3CC` |

## Layout and accessibility

- Use an 8pt spacing grid.
- Cards use 20–24dp corner radii; buttons use 16–18dp.
- Interactive targets must be at least 48dp.
- Keep status explicit in text, not colour alone.
- Provide Arabic RTL layouts with mirrored reading order and alignment.
- Keep English, Arabic, and French copy concise and localized.
- Respect reduced-motion preferences and avoid making animation the only way to understand state.

## Screen references

1. Cover, visual tokens, typography, spacing.
2. Home: Daily Discovery, Mind Duel, short play, progress, four-tab navigation; includes Arabic RTL.
3. Mind Duel creation and invite/waiting states.
4. Mind Duel prediction and locked state.
5. Mind Duel reveal and per-round evidence.
6. Daily Mind Moment intro, answer, reveal.
7. Mind Passport constellation and readable theme-list concept; includes Arabic RTL.
8. Weekly Wrapped with honest local metrics and an empty state.

## Data integrity notes

- Values shown in mockups (for example levels, XP, streaks, weekly counts, and theme totals) are illustrative layout content, not live player data.
- Weekly Wrapped must only use locally recorded sessions and must not invent population comparisons.
- Passport progress must be derived from the current question registry and persisted player activity.
- Do not present any score as a scientific personality or compatibility diagnosis.

## Implementation review checklist

- [ ] Compare each implemented screen with the reference at phone width.
- [ ] Verify Arabic RTL and English/French layouts.
- [ ] Check small-screen scrolling, keyboard overlap, and large text.
- [ ] Check 48dp targets, semantic labels, contrast, and status text.
- [ ] Verify empty, loading, disabled, error, and completed states.
- [ ] Confirm all displayed metrics are backed by actual app data.
- [ ] Treat any mismatch between mockup and approved product behavior as a reason to update the mockup, not invent behavior in code.
