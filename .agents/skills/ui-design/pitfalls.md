# UI pitfalls

Traps that shipped in real projects and passed review. Each has the symptom and the fix. Most are web-specific; the idea behind them usually holds on other platforms.

## Accessibility and contrast

- **One accent colour for everything.** A bright brand colour can pass 3:1 for borders and focus rings but fail 4.5:1 as text or under white text. Split it into tokens by role: non-text, text, and fill under text.
- **Scanners never check hover and focus states.** Hover text at 3.8:1 passed every page scan. Keep state colours in tokens and check every token pair in every theme with a script.
- **Translucent focus rings** fail 3:1 on light surfaces. Use a solid ring with a gap (an inner ring in the surface colour, an outer ring in the accent).
- **Forced-colours mode** (Windows contrast themes) drops shadows and backgrounds. A focus ring drawn as a shadow after `outline: none` vanishes. Use `outline: 2px solid transparent` instead, and a forced-colours rule for custom switches and pressed states.
- **Quiet icons still need 3:1** against their surface, also in the idle state.
- **Scroll reveals hide content from the scanner.** Elements still at `opacity: 0` are skipped or reported half-faded. Scan with every reveal finished and transitions turned off, in every theme, at phone and desktop width.
- **`aria-hidden` to silence a scanner** breaks screen readers. Fix the cause.
- **A status live region inside a hidden box** is not reliably announced. Keep one always-present, visually hidden live region and write the text into it.
- **Language of parts.** Put the `lang` attribute on the foreign-language element only, not on a wrapper that also holds text in the page language.
- **A scan of the home page only.** Each layout has its own bugs. Scan one page of every layout. Spend 10 minutes with a real screen reader too.

## Layout

- **Horizontal scroll from content, not layout.** Inline code holding a URL forced a page to 463 px; a long word stretched a `1fr` grid column. Use `overflow-wrap: anywhere` on inline code and chips, `minmax(0, 1fr)` for text columns, and let wide tables and code scroll in their own box. `overflow-x: hidden` on the body hides the symptom and breaks sticky elements.
- **Layout shift when web fonts swap in.** The fallback has other widths, so text rewraps. Declare metric-matched fallback faces (`size-adjust`, `ascent-override`, `descent-override`, `line-gap-override`), one per weight range in use; measure them in the browser. Keep `font-display: swap`.
- **Font swap on every dev-server reload** comes from the dev server's `no-cache` header, not from the site. Fix the header in dev; do not "fix" the site's CSS.
- **A partial token set drifts.** Colours-only tokens grew to about 45 font sizes, 55 spacing values and a 900 px breakpoint in CSS against 901 px in script. Keep breakpoints in one source and check that CSS and script agree.
- **Stylesheets outside the token pipeline** (a standalone docs or email stylesheet) miss token changes. List them in the design brief and update them when a primitive changes.
- **Fixed large gaps around every figure** read as empty bands in long text and strand figures on a phone. Scale breaks with the text size.
- **Whitespace removed by HTML minification** can join a word to the next inline element ("entrykey"). Read the rendered text, not only the layout.

## Motion

- **Content hidden forever when the script fails.** Hide only under a class that the head script sets, and drop it after a timeout.
- **A filter on the parent of an animated element** recomputes the filter on every frame. Put the filter on the animated element itself.
- **Animating `border-radius`, `clip-path` or a filter** on a photo repaints it every frame and stutters on phones. Animate opacity and transforms only; use `steps()` for a slow morph.
- **Scroll effects driven by script lag behind the finger** (seen as jitter on iOS). Use scroll-driven animations where supported; keep the script as a fallback. Write `animation-timeline` as a longhand: a minifier can fold it into a shorthand that browsers reject.
- **A title that writes itself letter by letter between lines that already settled** reads as a broken page. Let the split text lead its group, with what follows waiting until it has arrived, or reveal the group as a whole without the split.
- **Per-index stagger delays in markup** also stagger items that arrive one at a time. Stagger each batch that enters together, in script, capped at a few steps.
- **A load animation that jumps.** An animation started during parsing runs before the first paint and loses its start. Start it two animation frames after fonts are ready, with a timeout fallback.
- **A photo that pops in halfway through its reveal.** Wait for the image to decode (capped) before its reveal; never hold text back for images.
- **A fade on the largest element delays LCP.** Show what is in view at load at once, or animate only a transform on it.
- **A zoom on an unframed photo reads as the picture growing.** Zoom only inside a clipping box.
- **Reveal and hover fight** when both set `transform`. Use the separate `translate` and `scale` properties for one of them.
- **A whole-page crossfade** shows two pages at once. Use a fade-through and keep the menu out of the snapshot.
- **An effect on a captured element vanishes in a view-transition snapshot** (Safari leaves out the element's own opacity). Put the effect on a separate layer.
- **A dimmed page cut straight to the new page** when the browser skipped the transition. The next page must bring its content in itself. Test with `skipTransition()`.
- **A progress line that flashes full width** when a load just outlasts its delay. Freeze it and fade it out. Test with waits just over the delay.
- **A duration token read in script is 1000 times too small**: a minifier writes `400ms` as `.4s`. Parse both units.
- **Prerendering the next page** runs its scripts early: analytics count visits that never happened and entrances play unseen. Prefer prefetch plus click feedback.
- **A page left dimmed after a cancelled navigation** (a download, a stopped load). Clear the feedback on page show and after a timeout; give links to files no feedback.

## Checking

- **Computed styles can be right while the page is wrong** (specificity, CSS order after bundling, wrapper elements). Take screenshots.
- **A browser pane that is hidden runs no frames.** Verify long pages with fresh loads and instant scrolling, or use headless Playwright.
- **Headless screenshots from a container never finish** when the content security policy upgrades requests to https on the host alias. Bypass the CSP in the test browser context.
- **The editor shows what the page shows.** If users edit content in an admin or CMS, every media block previews as itself and every entry opens. Open the touched entries after a schema change.
- **Social previews**: messengers crop the title from the right, so put the brand first; give the share image absolute URL, width, height and alt. Preview builds must not advertise the production URL as canonical; mark them `noindex`.
