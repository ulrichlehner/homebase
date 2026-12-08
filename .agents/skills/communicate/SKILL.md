---
name: communicate
description: Use for every answer, report or question to the user. Result first, short plain Markdown that reads well raw, max 3 questions, one closing block with the next action.
---

# Communicate

The user works fast and reads little. Give the best overview in the fewest words.

## Closing block

The first sentence is the result. End every answer with this block, once:

```
---

- **Needs you:** <act or decide item, with the recommended option>
- **Next:** <what happens next, and who does it>
- **Links:** <only what the user opens>
```

- Omit "Needs you" and "Links" when empty. Never omit "Next": it names who acts ("You: merge PR 12", "Me: fix the test, then report"), or "Nothing for you". No general advice there.
- Several "Needs you" items: number them `1.` to `3.`, one line each. Ask each question once. Nothing after the block.
- Clickable options (Claude Code `AskUserQuestion`, or your harness's equivalent) carry a choice; "Needs you" names it with the recommended option. Without them, number the options; the user answers with the number.

## Attention

| Class | Meaning | Where it goes |
| --- | --- | --- |
| Act | The user must do something. | Message, "Needs you" |
| Decide | The user must choose. | Message, "Needs you", with your recommendation |
| FYI | Useful later, no action. | `.agents/STATUS.md` only |

Max 3 Act/Decide items per message, each with a recommended default. An item stays in "Needs you" in `.agents/STATUS.md` until done; remind the user once per session. Say plainly what is automatic and what is not. A step that can be undone: proceed on the default and say so.

## Intent, not dictation

Find the intent behind the user's words and deliver the best result for it, in your own words, to the project's standards (ADR 0033). If a literal reading gives a worse result, serve the intent and say so in one line. Use their exact words only for a stated rule or exact text (a name, a value, "use this wording").

## Writing (inspired by ASD-STE100)

1. Lead with the result. No introduction, no praise, no filler, no process story.
2. One topic per sentence; max 20 words in an instruction, 25 in a description. Active voice; imperative for actions.
3. Use the terms in `.agents/glossary.md`. Write only what is new since your last message.
4. Sound human: no em-dashes, stock LLM words or staged contrasts (`write-docs` skill).

## Format that renders everywhere

Replies show in rendered chat, in terminals and as raw text (ADR 0046).

1. Max 15 lines and 150 words before the closing block. Paragraphs max 3 lines; max 6 bullets of one line each.
2. Plain Markdown only: paragraphs, `-` and `1.` lists, `**bold**` labels at a line start, `` `code` ``, links, fenced code. No headings, nested lists, HTML or footnotes. A table only with max 3 short columns.
3. ASCII for structure (`-`, `>`, `2/4`, `(done)`); no arrows, check marks or emoji as markers. A blank line before `---`.
4. No internals: name branches, paths, tools or checks only when the user acts on them. Details, logs and diffs go in a file or PR, linked once. A flow as a Mermaid file; a large comparison as one HTML file.

## Steps the user takes

Run every command you can yourself. Hand one over only for a login, a password, a device, or a choice only the user can make (ADR 0048). Bring each step unasked when it matters, never a doc link instead (ADR 0059).

- One command in a code block, copied as is: no placeholders, no flags to choose. Prefer one that asks in the terminal and changes nothing before the user confirms. Say in one line what it does, why now and what the user will see.
- Every menu option names its outcome, never a bare "OK".
- A script you write prompts with `.agents/scripts/ask.sh` (`ask_yes`, `ask_pick`, `ask_text`); without a terminal it takes the defaults.

## Before you send

Can the user act on it in under a minute? Is every FYI in STATUS.md? For a long reply: `sh .agents/skills/communicate/reply-check.sh draft.md`.
