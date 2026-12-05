---
name: github-setup
description: Apply the playbook's GitHub repository standard - squash-only merges with the PR title as commit, branch ruleset with required checks, Actions allowed to open release PRs. Use when the user sets up a new repo, adopts the playbook in an existing repo, or asks about merge strategy, branch protection or release setup.
---

# GitHub setup

One standard for every repo, so Conventional Commits, releases and agents work together (ADR 0018).

## The standard

| Setting | Value | Why |
| --- | --- | --- |
| Merge methods | squash only | One commit per PR. Its message is the PR title, a Conventional Commit, so release-please reads one clean line per change. |
| Squash commit | title = PR title, body = PR body | The PR description is kept in history. |
| Branches | delete after merge, auto-merge on, no "update branch" prompt | Less manual work. Branches need not be up to date: squash merge and the PR checks are enough. |
| Default branch ruleset | PR required, no force-push, no deletion, linear history, conversations resolved | Every change is reviewed and checked. |
| Required checks | every CI job that ran on the last 5 PRs (any language or build tool), plus `dependencies` and `secrets` | Red or running CI cannot merge. A PR cannot merge before the PRs it depends on (ADR 0023). Session start reminds you when a job runs but is not required (`required-checks.sh`). |
| Approvals | 0 for a solo repo, 1+ for a team | A solo developer cannot approve their own PR. |
| Bypass | repository admins, through a PR only | PRs opened by GitHub Actions (release-please) do not trigger CI, so their checks never report. An admin can still merge them. |
| Security | Dependabot alerts and security updates, secret scanning with push protection, CodeQL default setup | Known vulnerabilities and leaked keys are caught without extra tools. Free on public repos; skipped where a private repo lacks GitHub Advanced Security. |
| Actions token | read-only by default, may create and approve PRs | Needed by release-please and the self-update. Workflows ask for write access explicitly. |

## Apply

The user runs one command in the project folder. Nothing else, no website steps:

```sh
./agent github-setup
```

It reuses a GitHub login (GH_TOKEN, gh, or the git credential helper of the editor) or logs in once with a device code; the login stays in the login volume. It shows the settings and a menu: save them to GitHub, edit the required checks or approvals first, or cancel. It changes nothing before the user chooses Save. Options for scripts and CI (no terminal): `--dry-run`, `--yes`, `--approvals 1`, `--checks "ci,lint"`, `--repo owner/name`.

As an agent: never apply without the user's confirmation. These settings affect everyone with access. Suggest the command, or run it with `--dry-run` and show the plan.
Run it again after you add or rename a CI job, so the required checks stay correct. Session start tells you when it is due.
Admins can still bypass the ruleset in a PR (needed for bot PRs whose checks never run). GitHub then offers "Merge without waiting for requirements"; do not use it for PRs whose checks run.

## Releases

With this standard, release-please (or a similar tool) works without extra setup: every squash commit is a Conventional Commit, and the release PR merges like any other PR.
