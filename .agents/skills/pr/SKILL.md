---
name: pr
description: Write a pull request title and description that a reviewer understands in one minute. Conventional Commit title, why first, evidence, closing block. Use whenever you open or update a pull request.
---

# Pull request

The reviewer is busy. The PR title becomes the squash commit, so it also becomes the changelog line.

## Title

- A Conventional Commit: `<type>(<scope>)?: <summary>`, max 72 characters, imperative ("add", not "added").
- `feat` and `fix` appear in the changelog and bump the version. Pick the type with care.
- Breaking change: add `!` after the type and explain it under "What changes".

## Body

A PR is a message to a busy person. Write it like a reply (`communicate` skill): clear structure, short plain sentences, nothing the reviewer must decode. Use `.github/pull_request_template.md`.

1. **Why** first: max 3 lines, 60 words. The problem or goal, then a link to the OpenSpec change, issue or ADR. Do not repeat their content.
2. **What changes**: 3-7 bullets, one line each, max 25 words. Behaviour, not files: the diff shows files. Most important first.
3. **Checks**: one line per check with its result (`verify` skill), max 25 words. No result, no claim.
4. End with the closing block. "Needs you" names the review focus or a decision.
5. Max 30 lines. Put long output (logs, benchmarks, file lists) in a collapsed `<details>` block or a linked file.
6. Plain words, one fact per line. No internals the reviewer does not need (tool names, session steps). No filler: no "This PR...", no summary of the summary, no emoji lists.
7. Keep the description true. After new commits, update it in the same turn. Describe the state the branch ends in, not the attempts on the way. Also update a PR that someone else opened on your branch.
8. For a change users see, fill in "How to check": numbered steps, where, at which width, what to do, what should happen. Delete the section otherwise.
9. For a risky change (data, deploy, security, breaking), add a line under "What changes": `Risk: <what could break>; undo: <how>`.

The required `pr-text` check enforces the title, the filled sections and the limits in rules 1, 2, 3 and 5 (`sh .agents/scripts/pr-text.sh` with `PR_TITLE` and `PR_BODY` set). Run it before you open the PR. It skips bot PRs.

## Order

A PR that needs another PR first must say so, so it cannot merge too early (ADR 0023).

- A chain of PRs that build on each other: use a stacked PR (`gh stack`, or open each PR against the branch below it). GitHub merges a stack bottom-up.
- A PR that needs an independent PR: add a line `Depends on #<number>` to the description. The required `dependencies` check stays red until that PR is merged or closed. After it merges, update the branch to re-run the check.
- Merge the release PR last, after the feature PRs that belong in the release. Its checks do not run, so nothing blocks it automatically.

## Size

- Aim for under 400 changed lines. Split larger work into PRs that each pass checks alone.
- One concern per PR. A refactor and a feature are two PRs.
- Mark unfinished work as a draft.
