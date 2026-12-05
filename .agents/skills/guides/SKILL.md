---
name: guides
description: Offer, adopt and set up the playbook's optional guides (testing, UI design, maintenance, CI speed, dev tooling) - one clear multi-select choice that is never missed, then a PR that sets up the chosen ones. Use when session start lists open or wanted guides, after a playbook update, when adopting the playbook, and when the user asks which standards fit the project.
---

# Guides

The playbook has a small core that every project follows (`AGENTS.md`) and optional guides ([playbook ADR 0047](https://github.com/ulrichlehner/agent-playbook/blob/main/docs/adr/0047-core-and-optional-guides.md)). A guide is a skill with an "Adopt" section and a check. Until a project adopts it, a guide changes nothing and blocks nothing: no migration, no CI check, no session-start work.

`.agents/guides.md` lists the guides. `sh .agents/scripts/guides.sh` shows each one with its state. Choices live in `.agents/playbook.lock` as `guide <name> <state>` lines:

| State | Meaning | Session start |
| --- | --- | --- |
| open | Nobody chose yet. | Offers it, every session. |
| wanted | The user chose it; not set up yet. | Asks you to set it up. |
| adopted | Set up. Its check runs in CI. | Nothing. |
| declined | The user said no. | Nothing. `./agent guides` still lists it. |

## Offer

Never let an offer slip. When session start lists open guides, offer them in your first answer, before other work, and again every session until each one is adopted or declined.

A guide the project already meets (its check passes) is kept without a question: the installer and session start record it as adopted. Say so in one line ("Kept: testing, maintain"). Never ask the user to confirm what is already there.

1. Read the project first and pick a recommendation per guide: `ui-design` only with a user interface, `testing` where there is code, `ci-speed` where CI runs on PRs.
2. Ask one multi-select question about the open guides only: one option per guide, one line on what it brings, "(recommended)" on your picks. Pre-select the recommended ones where your harness can. Use your harness's question tool (Claude Code: `AskUserQuestion` with `multiSelect`; max 4 options per question, so split into two questions if needed). No open guides: ask nothing.
3. Say the outcome of each answer in the question, in plain words, so the user never has to guess:
   - Ticked: "I set it up in a PR for you to merge. Then I follow it, and CI checks it."
   - Not ticked: "Nothing changes now. I ask again next session." (Offer "Never" for the rest: then I stop asking.)
4. No question tool: a numbered list under "Needs you". The user answers with numbers, "all" or "none".
5. Also offer "Not now" (asked again next session) and "Never" for the rest (declined).

Record each answer at once:

```sh
sh .agents/scripts/guides.sh --set <name> wanted     # chosen; "adopted" if already set up
sh .agents/scripts/guides.sh --set <name> declined   # never
```

"Not now" records nothing: the guide stays open and comes back next session.

In a plain terminal, the user runs `./agent guides` for the same choice.

## Set up

For guides in state "wanted":

1. Work on a branch `agent-playbook/guides`.
2. For each guide, follow the "Adopt" section of its skill. Change no visible UI and write no new feature code; list larger work as "Needs you" decisions.
3. Run its check (the `check:` line in `.agents/guides.md`) until it passes. Then `sh .agents/scripts/guides.sh --set <name> adopted`.
4. Commit: `chore: adopt the <name> guide`. Open one PR with the `pr` skill, one line per guide.
5. Add "Merge the guides PR" to "Needs you". Close with "Next: you merge the PR."

## Leave a guide

The user can change their mind at any time: `--set <name> declined`. Outcome, say it like this: "I stop following it and CI stops checking it. Its files stay." Nothing is removed from the project; say what stays (for example the `## Tests` section) in one line.
