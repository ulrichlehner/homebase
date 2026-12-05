# UX rules

How a UI behaves for the person who uses it. Follow them for every change that a user sees or touches. A rule is broken only by the user's decision, recorded as an ADR.

The rules come from evergreen practice (Nielsen's heuristics, WCAG 2.2, Core Web Vitals) and from defects that shipped in real projects. Web examples are marked "Web:"; apply the same idea on other platforms. Known traps: [pitfalls.md](pitfalls.md).

## 1. Every action answers at once

1. **Visible response within 100 ms.** A press, click, tap or key changes something on screen in the next frames: a pressed state, the target's selected state, a dimmed page. A click that leaves the screen unchanged while the next view loads reads as ignored, even when the load is fast.
2. **Start the answer on the input, not on the result.** Never hold a navigation or request back to play an exit animation; it makes every action slower.
3. **Progress only for real waits.** Show an indicator only after about 400 ms, so a fast load does not flash it. It moves at once, never stands still, and never claims completion it has not reached. After about 10 s, say what is happening. It leaves as it is, fading out; it never jumps to "complete" on the way out.
4. **Pressed states work on touch and keyboard**, not only on hover. Web: iOS Safari applies `:active` only when the page has a touch listener.
5. **Say the result in words.** A sent form, a copied link, a changed setting confirm in text, near where the user looked, in a live region for screen readers.
6. **Never lose input.** A failed submit keeps every field and names the field to fix.

## 2. Navigation and wayfinding

1. **"Where am I" is always answered**: the current section is marked in the menu (not by colour alone), each view has one main heading, long pages show their outline.
2. **The back button is sacred.** Every view a user can reach has its own URL or route. Back returns at once, at the old scroll position, without replaying entrances or transitions. Never trap or rewrite history.
3. **Stable, shareable addresses.** Headings have ids for deep links; filter or tab state that matters is in the URL. Old URLs redirect.
4. **Jumps land in view.** An anchor jump or focus move lands below a fixed header, also when the header changes height.
5. **Links look like links.** Underlined in running text. The logo or wordmark leads home. A link that opens a new tab or window says so; only external tools and documents open one.
6. **The "not found" view helps**: it says what is missing and offers the way home and to the main sections.

## 3. Motion

1. **Motion explains; it does not decorate.** It shows where something came from or went, or confirms an action. Ambient motion is slow, subtle and optional.
2. **Reduced motion is respected everywhere.** Under the system setting, entrances, transitions and loops stop, and the view still reads complete and intentional. Never let motion alone carry information or hierarchy.
3. **Content is never held back.** Entrances play once per visit, not on back navigation, anchor jumps or keyboard focus. If the motion script fails, content shows after a short timeout.
4. **Move in reading direction.** Sweeps and staggers run left to right and top to bottom (in left-to-right languages). Nothing below a moving element settles before it.
5. **View transitions fade through; they never crossfade.** The old content leaves before the new arrives, so two views never show at once. Persistent chrome (the menu) stays on screen. Arriving content fades in place; a slide or rise on a view seen before reads as a layout shift. Text snapshots are never scaled or stretched. Every transition also ends well when the platform skips it.
6. **Animate only cheap properties** on large elements. Web: `transform` and `opacity`; no `clip-path`, `filter` or layout properties on photos or long text.
7. **Durations from tokens**: 100 to 200 ms for feedback, 200 to 500 ms for transitions, longer only for a deliberate signature moment. Decelerate what arrives, accelerate what leaves. A steep ease-out (expo) on opacity reads as a pop.
8. **Verify motion in frames**, not in settled screenshots: slow the duration tokens down and step through, and record real speed on a phone.

## 4. Layout and reading

1. **Mobile first, at 375 px**, then wider. No horizontal scroll at 320 px on any page, not only the changed one.
2. **No layout shift.** Media has dimensions or an aspect ratio. Web fonts swap in with metric-matched fallbacks and never block text. Nothing above the content is inserted after the first paint.
3. **Readable text**: body at least 16 px, lines of 45 to 75 characters, line height about 1.5, contrast per the [checklist](checklist.md).
4. **Spacing follows the content's structure.** A heading sits closer to what follows than to what precedes it. Breaks (paragraph, block, heading level, new section) grow one step each, in multiples of the body text size, not fixed large gaps.
5. **Never disable zoom**, text selection or the context menu. Web: form fields render at 16 px or more, or iOS Safari zooms in when one is tapped.
6. **Respect device edges**: safe areas on notched phones, the dynamic viewport for full-height layers.
7. **Essentials are visible without interaction.** Hover reveals only extras; on touch everything is reachable another way. Web: gate hover effects on `(hover: hover) and (pointer: fine)`.
8. **Stable rows.** Feedback on cards and rows uses colour or contained movement; a whole card does not lift or jump.
9. **Print works**: content prints without the chrome; links show their target where it matters.

## 5. Input: touch, pointer, keyboard

1. **Targets at least 44 x 44 px** on touch, with 8 px between neighbours.
2. **Everything works with the keyboard**: a visible focus ring, a skip link first, logical order, Escape closes overlays, focus returns to the trigger.
3. **Overlays own the screen while open**: focus trapped, background inert and not scrolling.
4. **Every gesture has a button too** (swipe in a gallery also has arrows and keys).
5. **No scroll hijacking.** The page scrolls at the speed and in the direction the user scrolls.

## 6. Media

1. **No autoplay with sound**, no autoplaying video. Video preloads metadata only.
2. **Responsive images**: sizes for phones, lazy loading below the fold, the first large image loaded with priority.
3. **Alt text describes the purpose.** Decorative images, and images in a link that its text already names, get empty alt text.
4. **Third-party embeds load on demand** and set no cookies before the user plays them.
5. **AI-generated images are labelled illustrations.** They never stand in for something real (a product, a place, a person, a result). Visible credit, alt text that starts with "Illustration of", no text or logos in the image.

## 7. Performance budgets

At the 75th percentile on a mid-range phone: Largest Contentful Paint 2.5 s, Interaction to Next Paint 200 ms, Cumulative Layout Shift 0.1. Ship static output first; add script only for behaviour that needs it, inline and small where it must run before the first paint. Prefetch the next view where the platform allows it; never prerender views whose scripts count visits or play entrances.

## 8. Theme

1. **Follow the system theme by default**; a manual choice persists and wins.
2. **No flash of the wrong theme**: set it before the first paint.
3. **A theme switch is calm**: one crossfade of the whole view, not every colour on its own.
4. **Check every theme** for every visual change.

## 9. Respect

1. **No dark patterns**: no pre-ticked consent, confirm-shaming, fake urgency, hidden costs, or pop-ups over the content.
2. **Privacy by default**: prefer cookieless analytics, no tracking before consent; the privacy page names what the product stores.
3. **Honest copy**: labels say what happens ("Send enquiry", not "Submit"). Errors say what went wrong and how to fix it, in plain words.

## Check before you report

On a production build or preview (not only the dev server), at 375 px and desktop width, in every theme:

- [ ] Every new or changed control responds within 100 ms, on touch and with the keyboard.
- [ ] A progress indicator never flashes: checked with an instant response, a slow one and one just over its delay.
- [ ] Back returns at once, at the old scroll position.
- [ ] Under reduced motion nothing travels, and the view is complete.
- [ ] In slowed frames: motion runs in reading direction, no two views show at once, no text is stretched.
- [ ] No horizontal scroll at 320 px; no layout shift while fonts and images load.
- [ ] Targets 44 px; focus ring visible; Escape and focus return work in every overlay.
- [ ] Nothing autoplays with sound; no pop-up covers the content.
