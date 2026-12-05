---
name: ui-design
description: Optional guide. Set up and keep a project's UX/UI standard - design brief, design tokens before components, measured accessibility, browser checks - and change an existing UI only with the user's OK. Use when a project has or gets a user interface (web, app, docs site, email, print), when you add or restyle a screen or component, or when you adopt the standard in an existing project.
---

# UI design

A UI stays consistent only when shared values (design tokens) and automated checks hold it together; good intentions are not enough. Use the stack's existing tools; do not build your own design system tool.

## Rules

1. **Brief first.** Before the first screen, write `docs/design-system.md`: audience, purpose, mood, what to avoid, brand assets, and where the tokens live. The user owns the aesthetic; you own consistency.
2. **Tokens before components.** Design tokens are named values (a colour, a spacing step, a duration) that components use instead of raw numbers. Define the full set in one pass: colour, typography, spacing, layout widths, breakpoints, radius, elevation, motion, z-index. A colours-only set is not a design system: the rest drifts and costs a refactor later.
3. **One source.** Tokens live in one file. Other formats (CSS, JS, native) are generated from it, or a check proves they match. For several outputs use the [Design Tokens (DTCG) format](https://www.designtokens.org/tr/2025.10/) with a generator such as Style Dictionary.
4. **Two layers.** Primitives hold values (`space-4`, `blue-600`). Semantic tokens name roles (`text-muted`, `surface-raised`, `gap-stack`). Components use semantic tokens only. Name by role or scale step, not by HTML element.
5. **No literals.** Components contain no raw colour, size, duration or breakpoint. If no token fits, add one. A bespoke value keeps a one-line comment that says why.
6. **Reuse the stack.** If the project uses a UI kit or framework theme (Tailwind, a component library, platform styles), map the tokens onto it. Do not run two systems side by side.
7. **Accessibility is measured.** WCAG 2.2 AA is the floor, in every theme and every state (hover, focus, selected). Run a check; do not trust your eyes. Details: [checklist.md](checklist.md).
8. **Every theme, every colour.** Each colour token has a value per theme. Follow the system theme by default, keep the user's choice, and apply it before the first paint.
9. **Every action answers at once.** A press changes something on screen within 100 ms. Show progress only after about 400 ms. Say the result in words. Never lose input.
10. **Motion explains.** It shows where something came from or confirms an action. Durations come from tokens. Under reduced motion the page is still complete.
11. **Follow the UX rules** in [ux.md](ux.md): navigation, motion, layout, input, media, performance budgets, theme, respect. Read [pitfalls.md](pitfalls.md) before you build motion, fonts, themes or overlays.

## Change an existing UI

A visible change to an existing UI is a breaking change for the user. Never make it silently, also not as part of a playbook update or a refactor.

1. **Audit, read-only.** List the gaps: raw literals, missing tokens, contrast failures, overflow, missing themes. Change nothing yet.
2. **Show the plan.** Group the gaps into small steps. For each step say what the user will see change. Separate "no visible change" (literal to token, same value) from "visible change".
3. **Ask per visible step**, with a recommendation and clickable options (apply, skip, later). Show options side by side when a look is in question; keep the alternatives the user did not pick.
4. **One PR per step**, with before and after screenshots at phone and desktop width, in every theme.
5. A known failure that the user does not want to fix now goes on a list that the check prints as a warning. Do not remove the check.

## Verify

Use the `verify` and `testing` skills, plus:

1. Run the project's UI checks: contrast of token pairs, no raw literals (`sh .agents/skills/ui-design/literals.sh`), an accessibility scan such as [axe](https://github.com/dequelabs/axe-core) on one page of every layout (entrance animations finished, transitions off), and an overflow check at 320 px on every built page.
2. Look in a real browser, on a production build or preview, at 375 px and at desktop width, in every theme, with reduced motion on. Check the console and network for errors, click through the changed interactions, then resize. Take screenshots: the styles in the inspector can be right while the page looks wrong. Read the text too.
3. For motion and loading: slow the animations down and step through them, and test waits just over each delay (for example a loading indicator's), not only fast and slow ones.
4. Run the "Check before you report" list in [ux.md](ux.md).
5. Report what you looked at. Say what you could not check, for example a real phone or a browser you lack.

## Adopt

This is a guide: it applies only when the project adopted it (`guides` skill). A project without a user interface declines it. Adopting changes no visible UI; it only writes a document:

1. Write `docs/design-system.md` from what the project already has: audience and mood if known, where the tokens live (or "none yet"), themes, and the UI kit in use. Ask the user only for what the code cannot tell you.
2. Add a section `## Audit`. Run the audit in "Verify" read-only and list the gaps: raw literals (`literals.sh`), missing token groups, contrast failures per theme, overflow at 320 px, missing reduced motion. Change no code.
3. Group the gaps into steps. Mark each one "no visible change" or "visible change", with one line on what users will see.

In the PR: one line, "design brief and read-only UI audit; no visible change". Then add one "Needs you" item: "Pick which UI steps to apply", offered as clickable options (apply, skip, later). Apply each chosen visible step in its own PR, with before and after screenshots.
