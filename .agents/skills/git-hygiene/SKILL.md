---
name: git-hygiene
description: Keep local git clean - work on short-lived feature branches, return to an up-to-date main when no feature is in progress, and delete merged branches. Use before starting new work, after a PR is merged, and when the user asks to clean up branches.
---

# Git hygiene

Local state must match reality: one branch per open PR, and `main` equal to `origin/main` (ADR 0019).

## Rules

1. Start every change from an up-to-date `main`: run `./agent tidy`, then `git switch -c <type>/<short-name>` (for example `feat/passkey-login`).
2. One branch per PR. Never commit directly to `main`.
3. After a PR is merged, run `./agent tidy`. It switches back to `main`, fast-forwards it, and deletes merged branches.
4. When no feature is in progress, the working copy is on `main` at `origin/main`.
5. Never delete a branch with unpushed commits or uncommitted changes. `tidy` keeps them and says why. Tell the user.

## Keep the repository small

History keeps every byte: a file deleted later stays in every clone and every CI checkout. On GitHub keep the repository, history included, well under 1 GB; Git warns at 50 MiB per file and GitHub refuses 100 MiB. Git LFS is no way out on the free plan: its quota is small.

1. Commit only what the product or a check needs, at the size it needs. Never commit build output or generated variants.
2. No working files (design sources, RAW photos, video masters, archives). Commit the exported file; keep sources in cloud storage.
3. Compress media before the commit. Test fixtures: placeholders or the lowest resolution that still catches the regression; update visual baselines only for intended changes.
4. Before you push, check what the branch adds: `git rev-list --objects origin/main..HEAD | git cat-file --batch-check='%(objectsize:disk) %(rest)' | sort -rn | head`. A jump of more than a few MB needs a reason in the PR.
5. On your own unmerged branch, squash away a large file you replaced (GitHub keeps the old PR commits cached for a while). Never rewrite `main` history without the user's OK; propose it with the numbers.

## Automatic

`tidy.sh --quiet` runs at every session start, through `.agents/scripts/session-start.sh`: by the SessionStart hook in Claude Code (`.claude/settings.json`), and by `AGENTS.md` rule 12 in other harnesses. It prints only what changed. It needs only git, no container.

## What `./agent tidy` does

Fetch with prune → leave a merged branch if the tree is clean → fast-forward `main` → delete local branches whose remote branch is gone, only if all their commits were pushed → list what it kept. It works because GitHub deletes the remote branch after a merge (`github-setup` turns this on).
