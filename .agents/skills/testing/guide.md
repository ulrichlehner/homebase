---
name: testing
description: Use when you add or change behaviour, fix a bug, apply an OpenSpec change, or set up tests. Unit, integration and end-to-end tests, one command per level, CI gate.
---

# Testing

Tests prove behaviour. Agents write them with the change, not after it ([playbook ADR 0041](https://github.com/ulrichlehner/agent-playbook/blob/main/docs/adr/0041-testing-standard.md)). Use the standard tools of the stack; do not build your own.

## Levels

| Level | Tests | Speed | Share |
| :-- | :-- | :-- | :-- |
| **Unit** | One function or module. No network, disk or clock: use fakes. | Milliseconds | Most tests |
| **Integration** | Real parts together: database, queue, file system, HTTP between own services. | Seconds | Some |
| **End-to-end** | A full user flow through the real interface (UI, CLI or API). | Slow | Few: the critical flows |

Test each rule at the lowest level that can prove it. Add a higher-level test only for what the lower levels cannot see.

Tools: the stack's standard runner (for example pytest, Vitest, `go test`, `cargo test`, JUnit). Integration with real services: Testcontainers or Compose services in the dev container. Browser end-to-end: Playwright.

## Scope

Test the code this project owns. Some projects wrap code that another repository owns and tests: a fork, a vendored upstream, a workspace around a checkout. That repository's tests and CI stay the gate for its code. List its test command in `## Tests` as a separate line (`- <repo> code: <command>`), run it before you send changes there, and do not copy its suite into this project's CI. A project with no code of its own marks each level `none - <reason>` and adds no test job.

## When to write tests

1. **Behaviour change.** Every OpenSpec scenario gets at least one test that checks its WHEN and THEN. Add the tests as tasks in `tasks.md`.
2. **Bug fix.** Test first. Write a test that fails because of the bug, see it fail, then fix the code and see it pass.
3. **Refactor.** No new tests. The existing tests must pass without change.
4. **Small fix without OpenSpec.** Add a unit test when the fix changes what code does.

## Rules

1. Test behaviour, not internals. A refactor that keeps behaviour must not break a test.
2. Name a test by the behaviour it proves: `rejects an expired token`, not `test_validate_2`.
3. Make tests deterministic: no sleeps, no real time, no random data without a fixed seed, no order between tests.
4. No calls to real external services. Use fakes, or local containers for integration tests.
5. Never skip, disable or weaken a test to get green. A flaky test is a bug: fix it or report it.
6. No coverage target. Cover each changed behaviour and its error paths.

## Run

1. Run tests in the dev container only: `./agent sh -c '<test command>'`, an editor task, or CI. Put every test tool in `.devcontainer/Dockerfile`.
2. List one command per level in a `## Tests` section of the project `AGENTS.md`, above the playbook block. A level the project does not have: `none - <reason>`.
3. With the `dev-tooling` guide: give VS Code and Zed the same test tasks (`Test: unit`, `Test: integration`, `Test: e2e`, `Test: all`) and one debug config `Tests (debug)`. `editor-check.sh` compares the names.
4. CI runs the same commands in the same dev container on every PR (for example with `devcontainers/ci`). Give the job a stable name, such as `test`, whatever the language, and make it a required check (`github-setup` skill; session start reminds you while it is not).
   Add no step that the editor does not run too (no `chmod` on the Docker socket, no extra `runArgs`): CI must start the container exactly as VS Code does.
5. While you work, run the tests of the changed code. Before "done", run all levels (`verify` skill).

## Example `## Tests` section

```
## Tests

Run in the dev container: `./agent sh -c '<command>'`.

- Unit: `npm test`
- Integration: `npm run test:integration` (starts Postgres with Testcontainers)
- End-to-end: `npx playwright test`
- All: `npm run test:all`
```

## Adopt

To set it up:

1. Find the project's test commands: package scripts, `Makefile`, CI workflows, the stack's default runner.
2. Add a `## Tests` section to `AGENTS.md`, above the playbook block: one command per level (unit, integration, end-to-end, all). Same format as in "Run" above.
3. Make each command run in the dev container: `./agent sh -c '<command>'`. Move missing test tools into `.devcontainer/Dockerfile`.
4. If the `dev-tooling` guide is adopted: add the test tasks (`Test: unit`, `Test: integration`, `Test: e2e`, `Test: all`) and a `Tests (debug)` config to both editors. Leave out levels the project does not have.
5. If CI does not run the project's own tests on PRs (see "Scope"), add a job that runs them in the dev container, for example with `devcontainers/ci`. Pin the action by commit SHA. It becomes a required check: say so in the PR.
6. Do not write new tests here. List missing levels as a "Needs you" decision.

In the PR: one line with the test commands per level and the CI test job. Name levels marked `none`.
