# Guides

Optional standards. A project adopts a guide only when it fits; until then the guide changes nothing and blocks nothing ([playbook ADR 0047](https://github.com/ulrichlehner/agent-playbook/blob/main/docs/adr/0047-core-and-optional-guides.md)). The `guides` skill offers them, and `./agent guides` picks them in a terminal. Choices are kept in `.agents/playbook.lock`.

Each guide is a skill of the same name. Its "Adopt" section sets it up; its check runs in CI once it is adopted.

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
