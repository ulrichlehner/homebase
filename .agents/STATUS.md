# Status

<!-- The agent keeps this file current. One row per workstream. Newest change first.
     State: planned | active | blocked | review | done. Remove "done" rows after one week. -->

Updated: 2026-12-05 23:00

## Needs you

- Review and merge the daily-values fallback PR, then the release PR.
- Review and merge the dev container PR (playbook 0.30.0).
- Pick which upgrades to do now: Dependabot lists open high or critical alerts, many for files that no longer exist (`databot/Pipfile.lock`, `databot/package-lock.json`).
- Choose the remaining optional guides: ui-design, dev-tooling (`./agent guides`).
- Move `docs/energy-fusion-plan.md` into an OpenSpec spec, or keep it as a doc.

## Workstreams

| Workstream | State | Next step | Blocker |
| --- | --- | --- | --- |
| fill-gaps-with-daily-values | review | merge the PR, then the release PR; archive the OpenSpec change | none |
| devcontainer-on-playbook-image | review | merge the PR | none |

## FYI

- OpenSpec was set up with its pinned version; the sandbox image could not be built in the setup environment.
