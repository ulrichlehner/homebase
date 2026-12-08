---
name: pr
description: Use whenever you open or update a pull request. Conventional Commit title, a context paragraph, bold-led summary lines, checks with results.
---

# Pull request

The reviewer is busy. The PR title becomes the squash commit, so it also becomes the changelog line.

## Title

- A Conventional Commit: `<type>(<scope>)?: <summary>`, max 72 characters, imperative ("add", not "added").
- `feat` and `fix` appear in the changelog and bump the version. Pick the type with care.
- Breaking change: add `!` after the type and explain it under "What changes".

## Body

A PR is a message to a busy person, often read on a phone. Write it like a reply (`communicate` skill): result first, short plain sentences, bold labels to scan. Use `.github/pull_request_template.md`; its order is the information architecture:

1. **Context first**: a plain paragraph, no heading, 1-3 sentences, 12-60 words. It tells a reader who knows nothing yet what the PR is for and why: the problem or goal and the area it touches. Link the OpenSpec change, issue or ADR; do not repeat their content. Not "This PR...": start with the situation. Example: `The login form rejected passkeys on iOS Safari, so iPhone users could not sign in. This adds the missing WebAuthn options (openspec/changes/passkey-ios).`
2. **Summary**, three bold lines right after: `- **Result:**` what is true after merge; `- **Needs you:**` the review focus or a decision (omit if none); `- **Next:**` what happens after merge, and who does it. Max 25 words each. The context says why; the Result says what you get. Do not say the same thing twice.
3. **What changes**: 3-7 bullets, one line each, max 25 words, most important first. Start each with the area in bold: `- **Login:** passkeys work on iOS Safari.` Behaviour, not files.
4. **How to check**, only for a change people see: numbered steps (where, which width, what to do, what should happen).
5. **Checks**: one line per check, the result first in bold, then what was checked in words, then the command: `` - **Pass:** all repo checks (`sh scripts/check.sh`) `` Results: Pass, Fail, Skipped, Not run. No result, no claim (`verify` skill).
6. **Notes**, only lines that apply, one bold label each: `**Spec:**` (rule 9), `**Risk:**` (rule 10), `**Migration:**`, and `Depends on #<number>` (plain, see Order).
7. Max 30 lines before the footer. Put logs, benchmarks and file lists in a collapsed `<details>` block or a linked file.
8. Plain words, one fact per line. Bold only labels, never whole sentences. No internals the reviewer does not need (tool names, session steps). No filler: no "This PR...", no summary of the summary, no emoji. No em-dashes or other LLM tells (`write-docs` skill, "Sound human").
9. A feature (`feat` or `!`) has a Notes line `**Spec:** openspec/changes/<name>`: the OpenSpec change the user agreed to (`spec-flow` skill). Without OpenSpec in the project: `**Spec:** none - <reason>`.
10. A risky change (data, deploy, security, breaking) has a Notes line `**Risk:** <what could break>; undo: <how>`.
11. Keep the description true. After new commits, update it in the same turn; in Claude Code and Codex a hook reminds you after each push. Describe the state the branch ends in, not the attempts on the way. Also update a PR that someone else opened on your branch.

The required `pr-text` check enforces the title, the context paragraph, the summary lines, the filled sections, the bold leads in What changes and Checks, the limits, no em-dashes, and rule 9 (`sh .agents/scripts/pr-text.sh` with `PR_TITLE` and `PR_BODY` set). Run it before you open the PR and before every later edit of the title or text: an edit runs the check again. It skips bot PRs.

## Ready means green

Never call a PR ready, done or ready to merge while a check is pending or red, or it has a merge conflict (merge the base branch and resolve it). After every push and every edit of the PR text, wait for the checks: `sh .agents/scripts/before-stop.sh --check [<number>...]` exits 1 while one fails or runs, or a PR conflicts (REST only, works where `gh pr` does not). Run it for every PR your reply names, fix what fails, and only then report. "Ready once CI finishes" is calling it ready: while a check runs, write "not ready yet" and name the check. Your PR stays yours until it merges: when another merge leaves it in conflict (label `conflict`, session start), merge the base and resolve it unasked.

## Order

A PR that needs another PR first must say so, so it cannot merge too early (ADR 0023).

- A chain of PRs that build on each other: use a stacked PR (`gh stack`, or open each PR against the branch below it). GitHub merges a stack bottom-up.
- A PR that needs an independent PR: add a line `Depends on #<number>` under Notes, without bold (the check reads that exact text). The required `dependencies` check stays red until that PR is merged or closed. After it merges, update the branch to re-run the check. A PR in a repo the check cannot read (a private repo of another organization) is skipped with a notice: check it yourself before you merge.
- Merge the release PR last, after the feature PRs that belong in the release. Its checks do not run, so nothing blocks it automatically.

## Size

- Aim for under 400 changed lines. Split larger work into PRs that each pass checks alone.
- One concern per PR. A refactor and a feature are two PRs.
- Mark unfinished work as a draft.
