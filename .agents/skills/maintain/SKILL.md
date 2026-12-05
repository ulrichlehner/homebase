---
name: maintain
description: Optional guide. Keep a project's stack current - do the upgrade work that Dependabot cannot - security fixes, major versions, runtime and framework upgrades, deprecations, failed update PRs, toolchain drift - with official upgrade guides and codemods, gated by tests. Use when session start lists maintenance or update PRs that wait, when a runtime nears end of life, and when the user asks to upgrade something.
---

# Maintain

Dependabot bumps versions. Some bumps need real work: code changes, config, a new runtime. That work is the agent's job, not the user's ([playbook ADR 0044](https://github.com/ulrichlehner/agent-playbook/blob/main/docs/adr/0044-maintenance-standard.md)). The user only merges, and decides when users of the project would notice a change.

Use the stack's own tools. Never write your own codemod or update bot.

## The stack

The project `AGENTS.md` has a `## Stack` section above the playbook block. One line per runtime, language, framework and major tool:

```
## Stack

- nodejs 22: `.devcontainer/Dockerfile`, `.nvmrc`; guide https://nodejs.org/en/about/previous-releases
- python 3.12: `.devcontainer/Dockerfile`, `pyproject.toml`
- django 5.2: `pyproject.toml`; codemod `django-upgrade`
- postgres 17: `compose.yaml`
```

- Start each line with the product name and release cycle as [endoflife.date](https://endoflife.date) writes them (`nodejs 22`, not `Node 22.11.0`). `due.sh` reads them to find end-of-life dates. A product that endoflife.date does not know is fine; it is skipped.
- After the colon: every file that sets the version, then the upgrade guide or codemod if known.
- Keep one version source per runtime where the stack allows it (for example `.nvmrc` read by the dev container and CI). Where it does not, the line lists every file, and an upgrade changes them all.

## What is due

`sh .agents/skills/maintain/due.sh` lists, for any language:

- open high or critical security alerts (Dependabot alerts);
- `## Stack` lines whose end of life has passed or is less than 6 months away;
- CI that got slower or is over its budget (fix it with the `ci-speed` skill).

Session start runs it once a day and also lists Dependabot PRs that did not merge on their own: major updates and updates with a failed check. Offer the work in your first answer with "Fix now (recommended)" and "Later". On "Later", add it to "Needs you".

Order: security fixes, then failed update PRs, then end of life, then major updates, then deprecations, then slow CI.

## Upgrade

One upgrade per PR, so a failure blocks only itself.

1. **Branch.** Work on the Dependabot PR's branch if there is one, otherwise `maintain/<name>-<version>`. Run `./agent tidy` first.
2. **Read before you change.** Read the release notes and the official upgrade guide for every major version between the current and the target version. List the breaking changes that touch this project (search the code for each removed or changed API).
3. **Step one major version at a time** when the guide says so (many frameworks do). Run the tests after each step.
4. **Official tools first.** Run the upgrade tool or codemod the project's maintainers publish, then fix the rest by hand. Examples: `npx @next/codemod`, `ng update`, `npx codemod`, `pyupgrade`, `django-upgrade`, `go fix`, `cargo fix --edition`, Rector (PHP), OpenRewrite recipes (Java, Kotlin), `dotnet upgrade-assistant`, `rails app:update`.
5. **Deprecations.** Run the tests with deprecation warnings shown (for example `python -W error::DeprecationWarning`, `node --throw-deprecation`). Fix those that the upgrade adds or that the next major version removes.
6. **Lockfile and toolchain.** Regenerate lockfiles with the package manager; never edit them by hand. Change the runtime version in every file that the `## Stack` line lists: dev container, CI, version files. Update the line.
7. **Gate.** All test levels and every required check pass (`testing` and `verify` skills). Never skip, weaken or delete a test to get green. Never pin back silently.
8. **Users.** Decide if users of the project notice the change: UI, API, CLI output, config, data format. If yes, it is breaking: explain who notices what, show a preview (diff or before and after screenshots), and offer "Preview first (recommended)", "Apply now", "Later". Never ship a visible change without the user's OK (`ui-design` skill for UI).
9. **PR.** `pr` skill. Title: `fix(deps): upgrade <name> to <version>` for a runtime dependency, `chore(deps): ...` for dev tools, with `!` when it is breaking for users. Body: what changed and why, the guide you followed, the codemods you ran, test evidence, and a "Breaking for users" section if needed.
10. **Hand over.** Add "Merge the <name> upgrade PR" to "Needs you". Close with "Next: you merge the PR."

## When an upgrade cannot be done now

For example, a library that the project needs does not support the new version yet.

1. Stop. Do not force it with patches or forks.
2. Write in the PR or issue what blocks it, with a link to the upstream issue.
3. Tell Dependabot to skip only that version (`ignore` with `versions`, and a comment with the reason and the link). Never ignore a whole dependency.
4. Add one "Needs you" line only if the user must decide (for example, replace the library). Otherwise put it in `.agents/STATUS.md` FYI and check again at the next maintenance.

## Drift without a version number

Some things rot without a version bump. Recheck them when you touch the area, and at least once a year:

- External scores and validators change their rules (for example how Lighthouse weights its scores, or the schema.org vocabulary for structured data). Aim for "passing", not a fixed score.
- Hosting and service dashboards rename settings and change defaults. If the docs describe setup steps there, compare them with the dashboard.
- Privacy and consent rules change. If the product has a privacy notice, compare it with what the product really stores and sends.

## Larger changes

Replacing a framework or a database, or a rewrite, is not maintenance. Plan it as an OpenSpec change (`spec-flow` skill) and record the decision (`adr` skill).

## Adopt

This is a guide: it applies only when the project adopted it (`guides` skill). Session start lists due maintenance only then. To set it up:

1. Find the runtimes, languages, frameworks, databases and major tools, and every file that sets their version: `.devcontainer/Dockerfile`, CI workflows, version files (`.nvmrc`, `.python-version`, `.tool-versions`, `rust-toolchain.toml`, `go.mod`), package manifests, Compose files.
2. Add the `## Stack` section (see "The stack") to `AGENTS.md`, above the playbook block. Use endoflife.date names where they exist.
3. Where two files set the same runtime version to different values, list it in the PR. Do not fix it here.
4. In `.github/dependabot.yml`, add a block for every package ecosystem, with the two groups (minor and patch, major).
5. Run `sh .agents/skills/maintain/due.sh`. If it lists anything, add one "Needs you" item: "Pick which upgrades to do now". Do not upgrade here.

In the PR: one line with the stack list and the Dependabot ecosystems added.
