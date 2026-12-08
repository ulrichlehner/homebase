# UI checklist

Use it to set up tokens, and before you report UI work as done. Each item prevents a common defect.

## Tokens

- [ ] Colour: surfaces, text (normal, muted, faint), border, accent, focus, and status (success, warning, error, info) kept apart from the brand accent.
- [ ] Accent split by role when one colour cannot pass every pair: non-text (3:1), text (4.5:1), and fill under text (4.5:1).
- [ ] Typography: font families with full fallback stacks, a size scale of at most about 12 steps, line heights, letter spacing, weights.
- [ ] Spacing: a primitive scale on a 4 px grid, plus role tokens: inset, inline gap, stack gap, group gap, section gap. Breaks in running text (paragraph, block, heading by level) scale with the body text size.
- [ ] Layout: container widths, header height, scroll offset for anchor jumps.
- [ ] Breakpoints: 3 to 5 named ones. Code that needs them (JS, native) reads the same source, or a check proves they match.
- [ ] Every number with a visual effect in script (offsets, thresholds, durations) reads a token.
- [ ] Radius, elevation, z-index, motion durations and easings.
- [ ] Stylesheets outside the token source (docs, email, print) are listed in the design brief, so a primitive change reaches them.

## Accessibility (WCAG 2.2 AA, every theme)

- [ ] Text contrast at least 4.5:1, large text and UI parts at least 3:1, including hover, focus and selected states. Automated page scans miss these states; check the token pairs.
- [ ] Focus ring visible and solid (not translucent), at least 3:1. It also shows in forced-colours mode. Non-text parts (icons, switch tracks, pressed states) at least 3:1 too.
- [ ] Everything works with the keyboard; overlays trap focus, close with Escape and return focus.
- [ ] Targets at least 24 x 24 px; aim for 44 x 44 px on touch.
- [ ] No information by colour alone. One `h1` per page; headings in order. Zoom is never disabled.
- [ ] Forms: every field has a label; errors are tied to their field and announced.
- [ ] The scan ran on one page of every layout, with all entrance animations finished. See [pitfalls.md](pitfalls.md).
- [ ] Under reduced motion nothing moves that is not needed.

## Layout and loading

- [ ] Mobile first. No horizontal scroll at 320 px on any page. Long words and URLs wrap; grid columns can shrink below their content.
- [ ] No layout shift: media has dimensions or an aspect ratio; web fonts swap in with metric-matched fallbacks, never block text.
- [ ] Theme set before first paint; the platform knows it (for example CSS `color-scheme`), so native controls match.
- [ ] Text over images keeps its contrast (a scrim or solid surface behind it).
- [ ] Large elements animate only cheap properties (on the web: `transform`, `opacity`).

## Before you report

- [ ] Checks pass: token contrast, `literals.sh` (colours and spacing), `spacing-check.js`, accessibility scan, overflow.
- [ ] The UX check in [ux.md](ux.md) passes.
- [ ] Screenshots at 375 px and desktop, every theme, reduced motion on; once more with the spacing overlay.
- [ ] For a change to an existing UI: before and after screenshots, and the user's OK for each visible change.
