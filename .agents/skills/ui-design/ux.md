# UX rules

How a UI behaves for the person who uses it. Follow them for every change that a user sees or touches. Break a rule only when the user decides so, and record that decision as an ADR (`adr` skill).

The rules come from long-standing practice ([Nielsen's usability heuristics](https://www.nngroup.com/articles/ten-usability-heuristics/), [WCAG 2.2](https://www.w3.org/TR/WCAG22/), [Core Web Vitals](https://web.dev/articles/vitals)) and from common defects. Web examples are marked "Web:"; apply the same idea on other platforms. Common traps: [pitfalls.md](pitfalls.md).

## 1. Every action answers at once

1. **Visible response within 100 ms.** A press, click, tap or key changes something on screen in the next frames: a pressed state, the target marked as selected, or the current page dimmed while the next one loads. A click that leaves the screen unchanged while the next view loads reads as ignored, even when the load is fast.
2. **Start the answer on the input, not on the result.** Never hold a navigation or request back to play an exit animation; it makes every action slower.
3. **Progress only for real waits.** Show an indicator only after about 400 ms, so a fast load does not flash it. It moves at once, never stands still, and never shows more progress than is real. After about 10 s, say in words what is happening. When the wait ends, it fades out where it is; it never jumps to full first.
4. **Pressed states work on touch and keyboard**, not only on hover. Web: iOS Safari applies `:active` only when the page has a touch listener.
5. **Say the result in words.** A sent form, a copied link, a changed setting confirm in text, near where the user looked, in a live region for screen readers.
6. **Never lose input.** A failed submit keeps every field and names the field to fix.

## 2. Navigation and wayfinding

1. **"Where am I" is always answered**: the current section is marked in the menu (not by colour alone), each view has one main heading, long pages show their outline.
2. **The back button is sacred.** Every view a user can reach has its own URL or route. Back returns at once, at the old scroll position, without playing entrance animations or transitions again. Never trap or rewrite history.
3. **Stable, shareable addresses.** Headings have ids for deep links; filter or tab state that matters is in the URL. Old URLs redirect.
4. **Jumps land in view.** An anchor jump or focus move lands below a fixed header, also when the header changes height.
5. **Links look like links.** Underlined in running text. The logo or wordmark leads home. A link that opens a new tab or window says so; only external tools and documents open one.
6. **The "not found" view helps**: it says what is missing and offers the way home and to the main sections.

## 3. Motion

1. **Motion explains; it does not decorate.** It shows where something came from or went, or confirms an action. Ambient motion is slow, subtle and optional.
2. **Reduced motion is respected everywhere.** When the system setting "reduce motion" is on, entrance animations, transitions and loops stop, and the view still reads complete and intentional. Never let motion alone carry information or hierarchy.
3. **Content is never held back.** Entrance animations (content that fades or slides in when it first appears) play once per visit, not on back navigation, anchor jumps or keyboard focus. If the motion script fails, content shows after a short timeout.
4. **Move in reading direction.** Sweeps and staggers run left to right and top to bottom (in left-to-right languages). Nothing below a moving element settles before it.
5. **Page transitions fade out, then in; they never crossfade.** The old content leaves before the new arrives, so two views never show at once. What stays the same on every page (header, menu) stays on screen. New content fades in where it will stay; if it slides or rises into place on a view the user has seen before, it looks like the layout jumped. Text snapshots are never scaled or stretched. Every transition also ends well when the platform skips it.
6. **Animate only cheap properties** on large elements. Web: `transform` and `opacity`; no `clip-path`, `filter` or layout properties on photos or long text.
7. **Durations come from tokens**: 100 to 200 ms for feedback, 200 to 500 ms for transitions, longer only for a rare, deliberate effect such as a first-visit intro. Decelerate what arrives, accelerate what leaves. A very steep ease-out curve (for example exponential) on opacity looks like a sudden pop.
8. **Check motion while it runs**, not only in screenshots after it ends: slow the duration tokens down and step through, and record it at real speed on a phone.

## 4. Layout and reading

1. **Mobile first, at 375 px**, then wider. No horizontal scroll at 320 px on any page, not only the changed one.
2. **No layout shift.** Media has dimensions or an aspect ratio. Web fonts swap in with metric-matched fallbacks and never block text. Nothing above the content is inserted after the first paint.
3. **Readable text**: body at least 16 px, lines of 45 to 75 characters, line height about 1.5, contrast per the [checklist](checklist.md).
4. **Spacing shows the structure**: see section 5.
5. **Never disable zoom**, text selection or the context menu. Web: form fields render at 16 px or more, or iOS Safari zooms in when one is tapped.
6. **Respect device edges**: safe areas on notched phones, the dynamic viewport for full-height layers.
7. **Essentials are visible without interaction.** Hover reveals only extras; on touch everything is reachable another way. Web: gate hover effects on `(hover: hover) and (pointer: fine)`.
8. **Cards and list rows stay in place.** Hover or press feedback on them changes colour or moves something inside them; the whole card does not lift or jump.
9. **Print works**: content prints without header, menu and footer; links show their target where it matters.

## 5. Spacing and grouping

Space tells the reader what belongs together, before they read a word. Even spacing everywhere makes a page read as one long list.

1. **One scale.** All spacing comes from one scale on a 4 px grid (for example 4, 8, 12, 16, 24, 32, 48, 64, 96). Components use role tokens: inset (inside a box), inline gap (icon and label), stack gap (items in a group), group gap, section gap.
2. **Close means related.** Related items sit closer; unrelated groups sit further apart. If the reader needs a line or a box to see a group, the spacing failed.
3. **Inside is smaller than between.** A box's padding and the gaps inside a group are smaller than the gap to the next group. Each level up the structure takes at least one step more on the scale.
4. **Headings and labels belong to what follows.** The space above a heading is at least twice the space below it. A field label sits closer to its field than to the field before it.
5. **Nothing touches.** Text never meets a border, an edge or another box. Keep at least the smallest step between any two elements.
6. **Same relation, same token.** Equal relations get equal space everywhere. Running text spaces its breaks in multiples of the body text size, one step each: paragraph, block (image, table, quote), heading by level, section.
7. **Margins stay inside.** Space children with `gap` in flex and grid layouts, not with their margins. A box resets the outer margin of its first and last child; a container's first block drops its top margin.

Inspect spacing with your eyes, not only in the code: screenshots at 375 px and desktop width, once plain and once with the overlay of `spacing-check.js`. Then ask:

- Squint or blur the screenshot: do the groups still show without their lines and boxes?
- In every group, is the space inside smaller than the space between?
- Is every heading and label closer to what follows than to what comes before?
- Does anything touch?

## 6. Input: touch, pointer, keyboard

1. **Targets at least 44 x 44 px** on touch, with 8 px between neighbours.
2. **Everything works with the keyboard**: a visible focus ring, a skip link first, logical order, Escape closes overlays, focus returns to the trigger.
3. **Overlays own the screen while open**: focus trapped, background inert and not scrolling.
4. **Every gesture has a button too** (swipe in a gallery also has arrows and keys).
5. **No scroll hijacking.** The page scrolls at the speed and in the direction the user scrolls.

## 7. Media

1. **No autoplay with sound**, no autoplaying video. Video preloads metadata only.
2. **Responsive images**: sizes for phones, lazy loading below the fold, the first large image loaded with priority.
3. **Alt text describes the purpose.** Decorative images, and images in a link that its text already names, get empty alt text.
4. **Third-party embeds load on demand** and set no cookies before the user plays them.
5. **AI-generated images are labelled illustrations.** They never stand in for something real (a product, a place, a person, a result). Visible credit, alt text that starts with "Illustration of", no text or logos in the image.

## 8. Performance budgets

Measured for 3 of 4 visits (the 75th percentile) on a mid-range phone, the [Core Web Vitals](https://web.dev/articles/vitals) stay within: Largest Contentful Paint (main content visible) 2.5 s, Interaction to Next Paint (response to input) 200 ms, Cumulative Layout Shift (content jumping) 0.1. Ship static output first. Add script only for behaviour that needs it; keep script that must run before the first paint small and inline. Load the likely next view in the background (prefetch) where the platform allows it. Never fully render it in advance (prerender) if its scripts count visits or play entrance animations.

## 9. Theme

1. **Follow the system theme by default**; a manual choice persists and wins.
2. **No flash of the wrong theme**: set it before the first paint.
3. **A theme switch is calm**: the whole view changes in one short fade, not each colour on its own timing.
4. **Check every theme** for every visual change.

## 10. Respect

1. **No dark patterns**: no pre-ticked consent, confirm-shaming, fake urgency, hidden costs, or pop-ups over the content.
2. **Privacy by default**: prefer analytics without cookies, no tracking before consent. If the product has a privacy notice, it names what the product stores and sends.
3. **Honest copy**: labels say what happens ("Send enquiry", not "Submit"). Errors say what went wrong and how to fix it, in plain words.

## Check before you report

On a production build or preview (not only the dev server), at 375 px and desktop width, in every theme:

- [ ] Every new or changed control responds within 100 ms, on touch and with the keyboard.
- [ ] A progress indicator never flashes: checked with an instant response, a slow one and one just over its delay.
- [ ] Back returns at once, at the old scroll position.
- [ ] Under reduced motion nothing travels, and the view is complete.
- [ ] With animations slowed down: motion runs in reading direction, no two views show at once, no text is stretched.
- [ ] No horizontal scroll at 320 px; no layout shift while fonts and images load.
- [ ] Spacing: the self-check in section 5 passes in the screenshots; `spacing-check.js` findings are fixed or accepted with a reason.
- [ ] Targets 44 px; focus ring visible; Escape and focus return work in every overlay.
- [ ] Nothing autoplays with sound; no pop-up covers the content.
