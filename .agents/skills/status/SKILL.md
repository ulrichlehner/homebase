---
name: status
description: Keep .agents/STATUS.md as the one live overview of all work - state, next step and blocker per workstream. Use after each task report, when the user asks "where are we", and before any report to the user. Can also render STATUS.md as one HTML page.
---

# Status

`.agents/STATUS.md` is the user's single source of situational awareness.
The user must understand the state of all work in 30 seconds from this file alone.

## When to update

- After each finished task.
- When a workstream changes state or gets a blocker.
- Before you send a report to the user.

## Rules

1. One row per workstream. Use the states: `planned`, `active`, `blocked`, `review`, `done`.
2. "Needs you" at the top holds only Act and Decide items (see `communicate`). An item stays until it is done, also across sessions; then remove it. Session start reminds the user of each open item once.
3. "Next step" is one short imperative line.
4. FYI holds max 5 lines. Delete old FYI lines first.
5. Remove `done` rows after one week. The history lives in git and `openspec/changes/archive/`.
6. Update the `Updated:` time.

## HTML view

When the user asks for a visual overview, or there are more than 8 workstreams, write `.agents/status.html`:
one self-contained file, no external scripts, a table with state colours, and the "Needs you" items at the top.
Generate it from STATUS.md. Do not keep separate data.

## Answer "where are we?"

Answer from STATUS.md: the "Needs you" items, then one line per active or blocked workstream. Link the file.
