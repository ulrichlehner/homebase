---
name: verify
description: Use at the end of every task and before any "done" report. Find and run the project's checks (tests, lint, type check, build) and attach the evidence.
---

# Verify

"Done" means proven. A report without evidence is "unverified", not "done".

## Find the checks

Look in this order and use the first match:
1. The "Tests" and "Checks" sections in AGENTS.md (`testing` guide, where adopted).
2. `package.json` scripts (`test`, `lint`, `typecheck`, `build`), `Makefile`, `justfile`, `Taskfile.yml`.
3. Language defaults: `pytest`, `go test ./...`, `cargo test`, `mvn test`.
4. CI workflow files in `.github/workflows/`.

If you find checks that AGENTS.md does not list, propose adding them to a "Checks" section.

## Run

1. Run only the checks that cover the changed files first. Run the full suite once at the end.
2. Run tests in the dev container: `./agent sh -c '<command>'`.
3. If a check fails, fix it if your change caused it. Do not skip, disable or weaken a test to make it pass.
4. If a check was already failing before your change, report it. Do not fix unrelated failures without asking.
5. For UI changes, add a screenshot or a short description of what you looked at.
6. A change with a pull request is done only when its CI checks are green too, not only the local checks: `sh .agents/scripts/before-stop.sh --check` passes (`pr` skill, "Ready means green").
7. After a change to `.devcontainer/`, run `sh .agents/scripts/devcontainer-check.sh` (CI runs it on each PR that changes it): it starts the container like the editor and checks what the editor does first. Never prove it with a step the editor lacks. When the user reports a container that fails, it is done only when it starts where it failed, or the check reproduces the failure and then passes.

## Evidence

Report each check as one line: `<command> -> pass | fail (<short reason>)`.
