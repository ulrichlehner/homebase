---
name: github-setup
description: Use when setting up a new repo, adopting the playbook, or asked about merge strategy, branch protection or releases. Squash merges, ruleset with required checks.
---

# GitHub setup

One standard for every repo, so Conventional Commits, releases and agents work together (ADR 0018). It is a guide: a project gets its workflows and settings only after the user chose it.

## The standard

| Setting | Value | Why |
| --- | --- | --- |
| Merge methods | squash only | One commit per PR. Its message is the PR title, a Conventional Commit, so release-please reads one clean line per change. |
| Squash commit | title = PR title, body = PR body | The PR description is kept in history. |
| Branches | delete after merge, auto-merge on, no "update branch" prompt | Less manual work. Branches need not be up to date: squash merge and the PR checks are enough. |
| Default branch ruleset | PR required, no force-push, no deletion, linear history, conversations resolved | Every change is reviewed and checked. |
| Required checks | every CI job that ran on the last 5 PRs (any language or build tool), plus `dependencies`, `secrets` and `review-replies` | Red or running CI cannot merge. A PR cannot merge before the PRs it depends on (ADR 0023). Session start asks when one is missing. |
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

As an agent: never apply without the user's confirmation. These settings affect everyone with access.
Ask only when session start lists differences (`--check`, daily, read-only): offer once: "Apply now" (`--yes`, or the user runs the command) or "Don't ask again" (`--dismiss`, kept in `.agents/playbook.lock`; commit it). No answer: add "Run ./agent github-setup" to "Needs you" in `.agents/STATUS.md`; session start then stays quiet about it. A new difference asks again.
A private repo on GitHub Free has no rulesets (GitHub answers 403). The command then says so, skips the ruleset and required checks, and applies the rest. GitHub then also keeps auto-merge off; the command reads the setting back and says so. Dependabot PRs then wait for a person: `dependabot-automerge` merges only when the default branch requires checks. CI still runs on every PR, but nothing blocks a merge on red checks or open threads; check them yourself before you merge. With GitHub Pro, Team or Enterprise, or a public repo, run it again.
Admins can still bypass the ruleset in a PR (needed for bot PRs whose checks never run). GitHub then offers "Merge without waiting for requirements"; do not use it for PRs whose checks run.

## Adopt

1. `sh .agents/scripts/guides.sh --set github-setup wanted`, then run `./agent update`: the installer adds the guide's workflows (Dependabot merge on green CI, PR order, conflicts, review replies).
2. Show the user the plan: `./agent github-setup --dry-run`. Ask once, recommend yes. On yes: `./agent github-setup --yes`, or hand the user `./agent github-setup` if you lack admin rights.
3. Leaving the guide (`declined`) removes its workflows at the next update. The settings on GitHub stay until someone changes them.

## Releases

With this standard, release-please (or a similar tool) works without extra setup: every squash commit is a Conventional Commit, and the release PR merges like any other PR.
