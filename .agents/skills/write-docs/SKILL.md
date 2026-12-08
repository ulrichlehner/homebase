---
name: write-docs
description: Use when you write or change a README, doc, site copy, blog post, release notes or PR text. Short and plain, essentials first, and it must sound human.
---

# Write docs

The reader is busy and remembers little. Every doc must work on a first quick read (ADR 0029).

## Limits (checked by `sh .agents/scripts/docs-check.sh`)

- README: max 100 lines. Aim for one screen.
- Sentences: max 30 words. Aim for 20. One idea per sentence.
- No em-dash, and no en-dash with spaces around it (see "Sound human").

## Rules

1. Essentials first. What it is, how to start, where to go next. Details go into `docs/` and get a link.
2. One fact, one place. Link to it; never copy it.
3. Plain words. Simplified technical English: active voice, present tense, one term for one thing (`.agents/glossary.md`).
4. Short sections. Paragraphs of max 4 sentences. Use lists and tables for facts, code blocks for commands.
5. No history, no marketing, no "note that". Remove what the reader does not need to act.

## Sound human

Text that reads like an LLM wrote it loses the reader's trust (ADR 0054). This applies to every text a person reads: docs, READMEs, site copy, blog posts, release notes, commit and PR text.

1. **No em-dash.** No en-dash as punctuation either; a range such as 3–5 is fine. Use a period, comma, colon or parentheses. Checked by `docs-check.sh` and `pr-text.sh`.
2. **No filler openers or closers:** "In today's fast-paced world", "Let's dive in", "In conclusion", "I hope this helps".
3. **No stock LLM words:** delve, leverage, seamless, robust, tapestry, landscape, realm, elevate, unlock, pivotal, game-changer. Write "use", not "utilize".
4. **No staged contrasts:** "not just X, but Y", "it's not X, it's Y". State what it is.
5. **No reflexive threes.** List as many items as there are, not three for rhythm.
6. **Hedge once or not at all.** No "it's worth noting", "arguably", "generally speaking".
7. **Concrete, not vague.** Numbers and names, not "various", "a wide range of", "a lot".
8. **No teasers or staging:** no rhetorical questions as headings, no cliffhangers, no drama.

Read the text aloud. If a sentence sounds like a brochure, rewrite it as you would say it to a colleague.

## Layout and visual design

Readers scan before they read. Make the structure visible.

1. Headings name what the reader does or gets ("Quick start", "Updates"), not internals.
2. Bold the lead term of a list item or table row. No other emphasis, at most rarely italics. No bold scattered through sentences.
3. Tables for comparisons and reference; left-aligned (`:--`). Code blocks with a language for commands.
4. At most two callouts per doc (`> [!NOTE]`, `> [!IMPORTANT]`), for what the reader must not miss.
5. One diagram where a flow matters, as Mermaid, so it stays text and diffs.
6. Header, if any: a logo with light and dark variants (`<picture>`), one tagline, max 4 badges in one style.
7. Nothing decorative: no emoji headings or emoji bullets, no walls of badges, no images of text.

## README skeleton

```
# <Name>
<One line: what it is and for whom.>

## Start
<The fewest commands to run it.>

## Use
<The 3-5 things people do most, one line each.>

## More
<Links: docs/, contributing, license.>
```

## When you change a doc

1. Apply the rules to the parts you touch.
2. Run `docs-check.sh`. Fix what it reports.
3. If you move content, leave a link where it was.
