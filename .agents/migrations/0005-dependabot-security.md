---
id: 0005
title: Dependabot and security features
check: test -f .github/dependabot.yml && test -f .github/workflows/dependabot-automerge.yml
---

# 0005 Dependabot and security features

Dependabot keeps dependencies current with one grouped PR per week, merged on green CI. GitHub reports vulnerabilities and leaked keys (ADR 0036 upstream).

## Do

1. If `.github/dependabot.yml` or `.github/workflows/dependabot-automerge.yml` is missing, run the playbook installer once on this branch. Automatic updates cannot add workflow files.
2. In `.github/dependabot.yml`, add one block for each package manager the project uses. Use `fix` for runtime dependencies and `chore` for dev dependencies.
3. If the project already has `.github/dependabot.yml` or Renovate, merge the two into one config. Keep one tool.
4. Turn on the security features: show `./agent github-setup --dry-run`, ask the user once, then apply it. If you cannot, list it under "Needs you".

## Check

`.github/dependabot.yml` and the merge workflow exist.

## In the PR

One line: the ecosystems Dependabot now updates, and which security features are on.
