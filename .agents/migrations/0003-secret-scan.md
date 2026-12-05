---
id: 0003
title: Secret scan
check: test -f .github/workflows/secret-scan.yml
---

# 0003 Secret scan

Every PR is scanned for keys, tokens and passwords (`secret-scan` workflow, ADR 0034 upstream).

## Do

1. If `.github/workflows/secret-scan.yml` is missing, run the playbook installer once on this branch. Automatic updates cannot add workflow files.
2. Scan the whole history once: `sh .agents/scripts/secret-scan.sh --all`. If it finds a secret, tell the user to rotate it. Do not rewrite history.
3. On GitHub, make `secrets` a required check: show `./agent github-setup --dry-run`, ask the user once, then apply it. If you cannot, list it under "Needs you".

## Check

`.github/workflows/secret-scan.yml` exists.

## In the PR

One line: secret scan added, and the result of the history scan.
