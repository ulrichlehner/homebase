---
name: ci-speed
description: Optional guide. Keep CI fast as a project grows - run only what a change needs, cache dependencies, build outputs and container layers, cancel stale runs, set timeouts - and watch CI times so a slowdown is found and fixed, never weakening a check. Use when session start lists slow CI, when you add or change a CI workflow, when a CI run feels slow, and when the user asks to speed up CI.
---

# CI speed

Slow CI costs every PR a wait, and it gets slower in small steps that nobody notices. The agent keeps it fast and watches it ([playbook ADR 0045](https://github.com/ulrichlehner/agent-playbook/blob/main/docs/adr/0045-ci-speed-standard.md)). The user only merges.

Speed never wins over safety. Never skip, weaken or delete a test or a required check to save time. A required check always reports, also when it has nothing to do.

## Budget

PR checks finish in **10 minutes** or less, wall time. A project that needs more writes one line above the playbook block in `AGENTS.md`, with the reason:

```
CI budget: 20 min - the e2e suite drives three browsers.
```

## Watch

`sh .agents/skills/ci-speed/ci-time.sh` reads the last 300 successful GitHub Actions runs, for any language. It lists each workflow whose median time got 50 % (and 1 min) slower than the 30 runs before, and each PR workflow over the budget. `--report` lists every workflow with its median now and before.

Session start runs it once a day as part of due maintenance (`maintain` skill). When it lists a slowdown:

1. Find the cause. Compare a slow run with a fast one: `gh run view <id> --json jobs` gives every step's time. Look for a cache that misses ("Cache not found"), a step that grew, a new job, more tests, a slower runner, a queue wait.
2. If the cause is real growth that the project needs (for example many new tests), make it faster with the steps below anyway, and run them in parallel if that is not enough.
3. Fix it in a PR: `ci: <what>`, with times before and after (`ci-time.sh --report`, or the run times of the PR) as evidence.
4. If nothing can be fixed now, write the cause in `.agents/STATUS.md` FYI. Tell the user only when it needs a decision (for example a paid larger runner).

## Make it fast

In this order. Use the stack's own tools and official actions; do not write your own.

1. **Cancel stale runs.** Every workflow that runs on PRs has a concurrency group with `cancel-in-progress: true`, so a new push stops the old run. For runs on the default branch, keep them (`cancel-in-progress: ${{ github.event_name == 'pull_request' }}`).
2. **Set timeouts.** Every job has `timeout-minutes`, about 3 times its normal time. A hung job then fails fast instead of after 6 hours.
3. **Run only what the change needs.**
   - Workflow-level `paths:` filters are fine for workflows that are not required checks.
   - A required check must always report. Keep the job, and skip its expensive steps when the change does not touch their files (a `git diff --name-only` step, or `dorny/paths-filter`). Run everything on the default branch.
   - In a monorepo, test only the affected packages with the build tool's own command: `nx affected`, `turbo run --filter=...[origin/main]`, Bazel, Pants, Gradle build cache, `go test` (it caches by itself).
4. **Cache.**
   - Dependencies: the `cache` input of `actions/setup-node`, `setup-python`, `setup-java`, `setup-go`, `ruby/setup-ruby` (`bundler-cache`), `Swatinem/rust-cache`, or `actions/cache` with the lockfile hash in the key.
   - Build outputs: the build tool's cache (Gradle, Turbo, Nx, ccache, sccache, Bazel remote cache) in `actions/cache`.
   - Container images: `docker/build-push-action` with `cache-from`/`cache-to: type=gha`, or `devcontainers/ci` with `cacheFrom` and a pushed image. Put layers that change often (app code, weekly tool updates) last in the Dockerfile.
   - Check that the cache hits: a run with no change must say "Cache restored".
5. **Run in parallel.** Split independent checks into jobs. Split a test job over 5 minutes into shards with a `matrix` and the test runner's own sharding (for example `--shard`, `pytest-split`, `go test` per package). Keep one stable job name that sums them up, so the required check stays the same.
6. **Do less work.** Shallow checkout (`fetch-depth: 1`) unless a step needs history. Build once and pass the result to later jobs as an artifact. Native runners instead of emulation (for example `ubuntu-24.04-arm` for arm64).

## Check

`sh .agents/skills/ci-speed/ci-lint.sh` fails when a PR workflow has no `cancel-in-progress`, or a job has no `timeout-minutes`. It runs in CI once the guide is adopted.

## Adopt

This is a guide: it applies only when the project adopted it (`guides` skill). Session start watches CI times only then. To set it up:

1. Run `sh .agents/skills/ci-speed/ci-time.sh --report` and keep the output for the PR (times before).
2. Run `sh .agents/skills/ci-speed/ci-lint.sh` and fix each finding: `cancel-in-progress` in every PR workflow, `timeout-minutes` on every job (about 3 times its normal time).
3. Go through "Make it fast" for each workflow. Add what is missing and cheap. Keep every required check, and keep it reporting.
4. If PR checks need more than 10 minutes and cannot get under it now, add `CI budget: <n> min - <reason>` to `AGENTS.md` above the playbook block.

In the PR: one line per workflow changed, with the times before and, once CI ran, after.
