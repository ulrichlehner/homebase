# Status

<!-- The agent keeps this file current. One row per workstream. Newest change first.
     State: planned | active | blocked | review | done. Remove "done" rows after one week. -->

Updated: 2026-12-05 20:00

## Needs you

- Review and merge the playbook adoption PR.
- Decide: move the Python dev container onto the playbook image, so `./agent` works here (until then `./agent` cannot build its sandbox in this repo).
- Apply the GitHub settings: run `./agent github-setup` (squash merge, ruleset with required checks incl. `secrets` and `pr-text`, security features).
- Choose optional guides: testing, ui-design, maintain, ci-speed, dev-tooling (`./agent guides`).
- Move `docs/energy-fusion-plan.md` into an OpenSpec spec, or keep it as a doc.

## Workstreams

| Workstream | State | Next step | Blocker |
| --- | --- | --- | --- |
| adopt-agent-playbook | review | merge the adoption PR | none |

## FYI

- OpenSpec was set up with its pinned version; the sandbox image could not be built in the setup environment.
