<!-- Title: a Conventional Commit, max 72 characters, e.g. "feat(auth): add passkey login". It becomes the squash commit.
     Write it like a reply: result first, short plain words, one fact per line, bold labels to scan.
     The pr-text check enforces the format and the limits below. Delete the hints. -->

- **Result:** <!-- one line: what is true after merge -->
- **Needs you:** <!-- the review focus or a decision; delete the line if nothing -->
- **Next:** <!-- what happens after merge, and who does it -->

## Why

<!-- Max 3 lines, 60 words: the problem or goal. Link the OpenSpec change, issue or ADR. -->

## What changes

<!-- 3-7 bullets, one line each, max 25 words, most important first. Start with the area in bold.
     Name behaviour, not files. Example: - **Login:** passkeys work on iOS Safari. -->

-

## How to check

<!-- Only for a change people see: numbered steps (where, which width, what to do, what should happen).
     Delete this section otherwise. -->

## Checks

<!-- One line per check, max 25 words: the result in bold, what was checked, then the command.
     Results: Pass, Fail, Skipped, Not run. Example: - **Pass:** all repo checks (`sh scripts/check.sh`)
     Screenshot for UI changes. Logs and long lists go in <details> or a linked file. -->

-

## Notes

<!-- Only the lines that apply; delete the section if none. One bold label each:
     - **Spec:** openspec/changes/<name>   (a feature: the OpenSpec change; or "**Spec:** none - <reason>")
     - **Risk:** <what could break>; undo: <how>   (data, deploy, security, breaking)
     - **Migration:** none - <reason>   (if the project needs it)
     - Depends on #<number>   (another PR must merge first; no bold, the dependencies check reads it) -->
