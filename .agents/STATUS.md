# Status

<!-- The agent keeps this file current. One row per workstream. Newest change first.
     State: planned | active | blocked | review | done. Remove "done" rows after one week. -->

Updated: 2026-12-05 20:00

## Needs you

- Review and merge the guides PR (testing, maintain, ci-speed).
- Decide: move the Python dev container onto the playbook image, so `./agent` works here (until then `./agent` cannot build its sandbox in this repo).
- Apply the GitHub settings: in a terminal, run `sh .agents/skills/github-setup/setup.sh` (squash merge, ruleset with required checks, security features).
- Pick which upgrades to do now: Dependabot lists open high or critical alerts, many for files that no longer exist (`databot/Pipfile.lock`, `databot/package-lock.json`).
- Choose the remaining optional guides: ui-design, dev-tooling (`./agent guides`).
- Move `docs/energy-fusion-plan.md` into an OpenSpec spec, or keep it as a doc.

## Workstreams

| Workstream | State | Next step | Blocker |
| --- | --- | --- | --- |
| adopt-guides | review | merge the guides PR | none |

## FYI

- OpenSpec was set up with its pinned version; the sandbox image could not be built in the setup environment.
