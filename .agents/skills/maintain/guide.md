---
name: maintain
description: Use when session start lists due maintenance or waiting update PRs, a runtime nears end of life, or asked to upgrade. Do the upgrade work Dependabot cannot, gated by tests.
---

# Maintain

Dependabot bumps versions. Bumps that need real work (code, config, a new runtime) are the agent's job ([playbook ADR 0044](https://github.com/ulrichlehner/agent-playbook/blob/main/docs/adr/0044-maintenance-standard.md)). The user merges and decides on changes users notice.

Use the stack's own tools; never write your own codemod or update bot. A deployed system's own update job (backup, health check, rollback) is part of the deployment and stays.

## The stack

The project `AGENTS.md` has a `## Stack` section above the playbook block. One line per runtime, language, framework and major tool:

```
## Stack

- nodejs 22: `.devcontainer/Dockerfile`, `.nvmrc`; guide https://nodejs.org/en/about/previous-releases
- python 3.12: `.devcontainer/Dockerfile`, `pyproject.toml`
- django 5.2: `pyproject.toml`; codemod `django-upgrade`
- postgres 17: `compose.yaml`; updates: nightly update job (`ops/update.sh`)
```

- Start each line with the product and release cycle as [endoflife.date](https://endoflife.date) names them (`nodejs 22`, not `Node 22.11.0`); `due.sh` reads them for end-of-life dates and skips unknown products.
- After the colon: every file that sets the version, then the upgrade guide or codemod if known.
- If a job outside Dependabot applies minor and patch updates (for example images pinned to a major tag, `image: app:2`, and a server update job), add `updates: <job>` with its path. Dependabot then reports only major updates for that ecosystem (see Adopt).
- Keep one version source per runtime where the stack allows it (for example `.nvmrc`); else an upgrade changes every listed file.

## What is due

`sh .agents/skills/maintain/due.sh` lists, for any language:

- open high or critical security alerts (Dependabot alerts);
- `## Stack` lines whose end of life has passed or is less than 6 months away;
- CI that got slower or is over its budget (fix it with the `ci-speed` skill).

Session start runs it daily and lists Dependabot PRs that did not merge on their own (majors, failed checks). Offer "Fix now (recommended)" and "Later"; on "Later", add it to "Needs you".

Order: security fixes, then failed update PRs, then end of life, then major updates, then deprecations, then slow CI.

## Upgrade

One upgrade per PR, so a failure blocks only itself.

1. **Branch.** Work on the Dependabot PR's branch if there is one, otherwise `maintain/<name>-<version>`. Run `./agent tidy` first.
2. **Read before you change.** Read the release notes and official upgrade guide of every major version up to the target. List the breaking changes that touch this project (search the code for each removed or changed API).
3. **Step one major version at a time** when the guide says so (many frameworks do). Run the tests after each step.
4. **Official tools first.** Run the upgrade tool or codemod the project's maintainers publish, then fix the rest by hand. Examples: `npx @next/codemod`, `ng update`, `django-upgrade`, `go fix`, `cargo fix --edition`, Rector, OpenRewrite.
5. **Deprecations.** Run the tests with deprecation warnings shown (for example `python -W error::DeprecationWarning`, `node --throw-deprecation`). Fix those that the upgrade adds or that the next major version removes.
6. **Lockfile and toolchain.** Regenerate lockfiles with the package manager, never by hand. Change the version in every file the `## Stack` line lists, and the line.
7. **Gate.** All test levels and every required check pass (`testing` and `verify` skills). Never skip, weaken or delete a test to get green. Never pin back silently.
8. **Users.** If users of the project notice the change (UI, API, CLI output, config, data format), it is breaking: explain who notices what, show a preview, and offer "Preview first (recommended)", "Apply now", "Later". Never ship a visible change without the user's OK.
9. **PR.** `pr` skill. Title: `fix(deps): upgrade <name> to <version>` for a runtime dependency, `chore(deps): ...` for dev tools, with `!` when it is breaking for users. Body: what changed and why, the guide and codemods used, test evidence, and "Breaking for users" if needed.
10. **Hand over.** Add "Merge the <name> upgrade PR" to "Needs you". Close with "Next: you merge the PR."

## Holds and drift

An upgrade that cannot be done now (a needed library lacks support), and things that rot without a version number: follow `.agents/skills/maintain/hold.md`.

## Larger changes

Replacing a framework or a database, or a rewrite, is not maintenance. Plan it as an OpenSpec change (`spec-flow` skill) and record the decision (`adr` skill).

## Adopt

Session start lists due maintenance only once the guide is adopted. To set it up:

1. Find the runtimes, languages, frameworks, databases and major tools, and every file that sets their version: `.devcontainer/Dockerfile`, CI workflows, version files (`.nvmrc`, `.python-version`, `go.mod`), package manifests, Compose files.
2. Add the `## Stack` section (see "The stack") to `AGENTS.md`, above the playbook block. Use endoflife.date names where they exist.
3. Two files that set one runtime to different versions: list them in the PR; do not fix them here.
4. In `.github/dependabot.yml`, add a block for every package ecosystem, with the two groups (minor and patch, major). Where a `## Stack` line names an `updates:` job, ignore minor and patch instead (`update-types: ["version-update:semver-minor", "version-update:semver-patch"]`). Leave out the major group there, so each major gets its own PR. Pin and `ignore` Docker tags with a runtime suffix (`-jdk-21`).
5. Run `sh .agents/skills/maintain/due.sh`. If it lists anything, add one "Needs you" item: "Pick which upgrades to do now". Do not upgrade here.

In the PR: one line with the stack list and the Dependabot ecosystems added.
