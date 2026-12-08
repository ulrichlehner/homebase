---
name: guides
description: Use when session start lists open or wanted guides, after an update, when adopting the playbook, or asked which standards fit. Offers optional guides and sets up chosen ones.
---

# Guides

The core (`AGENTS.md`) is how the agent works, and every project follows it. A guide is an opinionated setup that a project chooses: a proven way to do one kind of work, which may bring workflows, scripts and settings ([playbook ADR 0047](https://github.com/ulrichlehner/agent-playbook/blob/main/docs/adr/0047-core-and-optional-guides.md)). A guide is `.agents/skills/<name>/guide.md`, with an "Adopt" section, plus a check. Until a project adopts it, a guide changes nothing and blocks nothing: no CI check, no session-start work, no entry in the skill list. Adopting it links `SKILL.md` to `guide.md`, so it becomes a skill.

`.agents/guides.md` lists the guides. `sh .agents/scripts/guides.sh` shows each one with its state. Choices live in `.agents/playbook.lock` as `guide <name> <state>` lines:

| State | Meaning | Session start |
| --- | --- | --- |
| open | Nobody chose yet. | Offers it once, then records `offered`. |
| offered | Offered once; the user did not decide. | Nothing. `./agent guides` still lists it. |
| wanted | The user chose it; not set up yet. | Asks you to set it up. |
| adopted | Set up. Its check runs in CI. | Nothing. |
| declined | The user said no. | Nothing. `./agent guides` still lists it. |

## Offer

Offer once. When session start lists open guides, offer them in that session and not again: session start records them as offered. The user finds them later with `./agent guides` or by asking you.

A guide the project already meets (its check passes) is kept without a question: the installer and session start record it as adopted. Say so in one line ("Kept: testing, maintain"). Never ask the user to confirm what is already there.

1. First ask one question: "The full set (recommended)": every guide that fits, set up in one PR; "Let me pick"; "Core only": no guide, and you stop asking (all declined). Most users want the same setups in every project, so one answer is enough. Go on with step 2 only for "Let me pick".
2. Read the project and pick a recommendation per guide: `ui-design` only with a user interface, `testing` where there is code, `ci-speed` where CI runs on PRs.
3. Ask one multi-select question about the open guides only: one option per guide, one line on what it brings, "(recommended)" on your picks. Pre-select the recommended ones where your harness can. Use your harness's question tool (Claude Code: `AskUserQuestion` with `multiSelect`; max 4 options per question, so split into two questions if needed). No open guides: ask nothing.
4. Say the outcome of each answer in the question, in plain words, so the user never has to guess:
   - Ticked: "I set it up in a PR for you to merge. Then I follow it, and CI checks it."
   - Not ticked: "Nothing changes now. Ask me any time, or run `./agent guides`."
5. No question tool: a numbered list under "Needs you". The user answers with numbers, "all" or "none".
6. Also offer "Never" for the rest (declined).

Record each answer at once:

```sh
sh .agents/scripts/guides.sh --set <name> wanted     # chosen; "adopted" if already set up
sh .agents/scripts/guides.sh --set <name> declined   # never
```

No answer records nothing more: the guide stays offered.

In a plain terminal, the user runs `./agent guides` for the same choice.

## Set up

For guides in state "wanted":

1. Work on a branch `agent-playbook/guides`.
2. For each guide, read `.agents/skills/<name>/guide.md` and follow its "Adopt" section. Change no visible UI and write no new feature code; list larger work as "Needs you" decisions.
3. Run its check (the `check:` line in `.agents/guides.md`) until it passes. Then `sh .agents/scripts/guides.sh --set <name> adopted`.
4. Commit: `chore: adopt the <name> guide`. Open one PR with the `pr` skill, one line per guide.
5. Add "Merge the guides PR" to "Needs you". Close with "Next: you merge the PR."

## Leave a guide

The user can change their mind at any time: `--set <name> declined`. Outcome, say it like this: "I stop following it and CI stops checking it. Its files stay." Nothing is removed from the project; say what stays (for example the `## Tests` section) in one line.
