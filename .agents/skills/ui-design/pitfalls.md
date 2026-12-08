# UI pitfalls

Mistakes that are easy to make and easy to miss in review. Each one has the symptom and the fix. Most examples are for the web; the idea behind them usually holds on other platforms too.

## Accessibility and contrast

- **One accent colour for everything.** A bright brand colour can pass 3:1 as a border or focus ring but fail 4.5:1 as text, or as a fill under white text. Split it into tokens by role: non-text, text, and fill under text.
- **Page scanners do not check hover and focus states.** A hover colour that fails contrast passes every automated page scan. Keep state colours in tokens, and check every token pair in every theme with a script.
- **Translucent focus rings** fail 3:1 on light surfaces. Use a solid ring with a gap: an inner ring in the surface colour, an outer ring in the accent.
- **Forced-colours mode** (Windows high-contrast themes) removes shadows and backgrounds. A focus ring drawn as a shadow after `outline: none` disappears. Use `outline: 2px solid transparent` instead, and add a forced-colours rule for custom switches and pressed states.
- **Quiet icons still need 3:1** against their surface, also when idle.
- **Content that fades in on scroll hides from the scanner.** Elements that are still invisible (`opacity: 0`) are skipped or reported with wrong contrast. Scan with every animation finished and transitions turned off, in every theme, at phone and desktop width.
- **`aria-hidden` to silence a scanner** hides the content from screen readers too. Fix the cause instead.
- **A status message in a hidden container** is often not announced by screen readers. Keep one live region (`aria-live`) that is always in the page and visually hidden, and write the message into it.
- **Language of parts.** Put the `lang` attribute on the foreign-language element only, not on a wrapper that also holds text in the page language.
- **Scanning only the home page.** Each page layout has its own bugs. Scan one page of every layout. Spend 10 minutes with a real screen reader too.

## Layout

- **Horizontal scroll caused by content.** A long URL or word that cannot wrap makes the whole page wider than the screen; in a grid, a `1fr` column grows to fit it. Use `overflow-wrap: anywhere` on inline code and tags, `minmax(0, 1fr)` for text columns, and let wide tables and code blocks scroll in their own box. `overflow-x: hidden` on the body only hides the symptom, and it breaks sticky elements.
- **Layout shift when web fonts load.** The fallback font has other letter widths, so text rewraps when the web font arrives. Declare fallback faces whose metrics match the web font (`size-adjust`, `ascent-override`, `descent-override`, `line-gap-override`), one per weight range in use, and measure them in the browser. Keep `font-display: swap`.
- **Fonts flash on every reload in development** when the dev server sends `Cache-Control: no-cache`. That is a dev-server setting, not a bug in the site. Fix the header in dev; do not change the site's CSS.
- **A partial token set drifts.** With tokens for colour only, sizes and spacing get typed by hand, and soon there are dozens of slightly different values, and a breakpoint in CSS that is 1 px off the one in script. Keep breakpoints in one source, and check that CSS and script agree.
- **Stylesheets outside the token pipeline** (for example a separate stylesheet for docs or email) miss token changes. List them in the design brief, and update them when a primitive changes.
- **One spacing value everywhere.** Every margin is 16 px, so a heading floats halfway between two blocks and a card's padding equals the gap between cards. Nothing groups. Pick values by relation (ux.md section 5), not by habit.
- **Margins that add up in boxes.** A paragraph's margin adds to its box's padding (a box with padding does not collapse it), so cards look bottom-heavy. Reset the first and last child's margin, or use `gap`.
- **Large fixed gaps around every image or block** look like empty bands in long text and on a phone. Scale breaks with the text size.
- **HTML minification can remove the space** between a word and the next inline element, so two words run together. Read the rendered text, not only the layout.

## Motion

- **Content stays hidden when the animation script fails.** Hide content for an entrance animation only under a class that a small script in the page head sets, and remove that class after a timeout.
- **A filter on the parent of an animated element** is recomputed on every frame. Put the filter on the animated element itself.
- **Animating `border-radius`, `clip-path` or a filter on a photo** repaints it every frame and stutters on phones. Animate `opacity` and `transform` only; for a slow shape change, use `steps()`.
- **Scroll effects driven by script lag behind the finger**, which shows as jitter on phones. Use CSS scroll-driven animations where the browser supports them, with the script as a fallback. Write `animation-timeline` as a longhand property: a minifier can fold it into the `animation` shorthand, which browsers then reject.
- **A heading that types itself out letter by letter after the text around it has already appeared** looks broken. Animate the heading first and let the rest of the group wait, or reveal the whole group at once.
- **Fixed animation delays per item in the markup** (item 1 waits 0 ms, item 2 waits 100 ms ...) also delay items that appear later one at a time, for example on scroll. Compute the delays in script, only for the items that appear together, and cap them at a few steps.
- **A page-load animation that jumps.** An animation started while the page is still loading runs before the first paint, so its start is lost. Start it two animation frames after the fonts are ready, with a timeout fallback.
- **A photo that pops in halfway through its fade-in.** Wait until the image is decoded (with a time limit) before you start its animation. Never hold text back to wait for images.
- **A fade-in on the largest element in view** delays Largest Contentful Paint (a Core Web Vitals score). Show what is in view at load at once, or animate only its `transform`.
- **A zoom on a photo without a frame** looks like the picture grows. Zoom only inside a box that clips it.
- **An entrance animation and a hover effect that both set `transform`** cancel each other. Use the separate `translate` and `scale` properties for one of them.
- **A page transition that crossfades** shows the old and new page at the same time. Fade the old page out first, then the new one in, and keep the menu out of the transition.
- **An effect on an element disappears during a view transition**, because the browser takes a snapshot of the element without it (Safari leaves out the element's own opacity). Put the effect on a separate layer.
- **The page stays dimmed when the browser skips a transition.** If a click dims the current page as feedback, the next page must bring its own content in, also when the browser skips the transition. Test with `skipTransition()`.
- **A loading bar that jumps to full width** when a load ends just after the bar appeared. Stop it where it is and fade it out. Test with waits just over the bar's delay.
- **A duration read from CSS in script is 1000 times too small**, because a minifier writes `400ms` as `.4s`. Parse both units.
- **Prerendering the next page** runs its scripts early: analytics count visits that never happened, and animations play where nobody sees them. Prefer prefetching it, plus instant feedback on the click.
- **The page stays dimmed after a navigation that did not happen** (a file download, a stopped load). Remove the feedback when the page is shown again and after a timeout. Give links to files no such feedback.

## Checking

- **Computed styles can be right while the page looks wrong** (selector specificity, CSS order after bundling, wrapper elements). Take screenshots.
- **A browser tab or pane that is not visible runs no animation frames**, so animations seem stuck. Check long pages with fresh loads and instant scrolling, or use a headless browser such as Playwright.
- **Headless screenshots from a container never finish** when the page's Content Security Policy forces `https` and the dev server only speaks `http`. Turn off the CSP in the test browser (Playwright: `bypassCSP`).
- **The content editor must show what the page shows.** If users edit content in a CMS or admin tool, every block previews as it looks on the page, and every entry opens. Open the changed entries after a change to the content schema.
- **Link previews in messengers and social media** cut long titles from the right, so put the brand first. Give the share image an absolute URL, width, height and alt text. Preview and staging builds must not name the production URL as canonical, and should be marked `noindex`.
