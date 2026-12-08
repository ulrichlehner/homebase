# Guides

Opinionated setups that a project chooses. The core in `AGENTS.md` is how the agent works; a guide is a proven setup for one kind of work, and it may bring workflows, scripts and settings. A project adopts a guide only when it fits; until then the guide changes nothing and blocks nothing ([playbook ADR 0047](https://github.com/ulrichlehner/agent-playbook/blob/main/docs/adr/0047-core-and-optional-guides.md)). The `guides` skill offers them, and `./agent guides` picks them in a terminal. Choices are kept in `.agents/playbook.lock`.

Each guide's text is `.agents/skills/<name>/guide.md`. Its "Adopt" section sets it up. Once adopted, it is listed as a skill and its check runs in CI. A `files:` line names files the installer adds only for a chosen guide.

## testing

Three test levels, a test with every change and a failing test first for each bug fix, one command per level, tests in CI.
check: grep -q '^## Tests' AGENTS.md

## ui-design

For projects with a user interface: a design brief, design tokens before components, measured accessibility, browser checks.
check: test -f docs/design-system.md && grep -qi '^## Audit' docs/design-system.md

## maintain

The agent does the upgrade work that update bots cannot: security fixes, major versions, end-of-life runtimes.
check: grep -q '^## Stack' AGENTS.md

## ci-speed

CI stays fast as the project grows: stale runs cancelled, timeouts, caches, and CI times watched.
check: sh .agents/skills/ci-speed/ci-lint.sh

## dev-tooling

Every dev tool in the dev container, and the same tasks and debug configs in VS Code and Zed.
check: test -f .devcontainer/Dockerfile && test -f .vscode/tasks.json && test -f .zed/tasks.json && sh .agents/scripts/editor-check.sh

## github-setup

The GitHub repo standard: squash merges, a ruleset with required checks, Dependabot merged on green CI, and checks for PR order, conflicts and review replies.
check: test -f .github/workflows/dependabot-automerge.yml && test -f .github/workflows/review-replies.yml
files: .github/workflows/dependabot-automerge.yml .github/workflows/pr-dependencies.yml .github/workflows/pr-conflicts.yml .github/workflows/review-replies.yml
