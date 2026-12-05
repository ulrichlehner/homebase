---
id: 0012
title: PR text check
check: test -f .github/workflows/pr-text.yml && grep -q '^## How to check' .github/pull_request_template.md && grep -q 'max 25 words' .github/pull_request_template.md
---

# 0012 PR text check

Every PR title and description is checked against the `pr` skill (`pr-text` workflow, ADR 0049 upstream): a Conventional Commit title of at most 72 characters, Why, What changes, Checks, `Result:` and `Next:` filled in, and short enough to read at once (max 30 lines, one-line bullets).

## Do

1. If `.github/workflows/pr-text.yml` is missing, run the playbook installer once on this branch. Automatic updates cannot add workflow files.
2. Bring `.github/pull_request_template.md` up to the kit template: the sections Why, What changes, How to check, Checks, the closing lines, and the length hints. Keep project additions that do not contradict it.
3. On GitHub, make `pr-text` a required check: show `./agent github-setup --dry-run`, ask the user once, then apply it. If you cannot, list it under "Needs you".

## Check

`.github/workflows/pr-text.yml` exists, and the PR template has the "How to check" section and the length hints.

## In the PR

One line: PR text check added, template updated.
