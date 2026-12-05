# Homebase

Home energy monitoring for a LINZ NETZ smart meter: portal readings as CSV, charts, a Home Assistant app, and a wM-Bus driver for live readings. See [README.md](README.md).

## Project rules

- **Public repo.** Never commit secrets or personal data, not even in messages, issues or examples: access code or key, meter ID or serial, metering point number, address, telegrams, readings. Personal values live in `.env` files (gitignored). Use placeholders like `<METER-ID>`.
- **Generic public text.** Commits, PR texts and docs describe a change generically (new feature, fix). Never name real incidents, personal meter numbers or dates.
- **Releases** of the app use release-please. The squash commit title decides the version (`docs/releases.md`). Merge the release PR last.
- **Data is irreplaceable.** Never delete or overwrite `<meterId>_readings.csv` or `original_charts/` in a data folder. Derived files must be repeatable: the same inputs give the same output.
- **App icon:** change the SVG in `linznetz_energy/assets/`, run `./homebase assets`, commit the PNGs.

## Commands

| What | Command |
| :-- | :-- |
| Tests (as CI, in Docker) | `./homebase test` |
| Tests (local Python or dev container) | `python3 -m pytest -q` |
| Smart meter driver tests | `smartmeter/tests/run.sh` (needs wmbusmeters, see `smartmeter/README.md`) |
| Icon check | `./homebase assets --check` |
| Docs check | `sh .agents/scripts/docs-check.sh` |
| Run a tool | `./homebase <command>` (list at the top of `./homebase`) |

## Where things are

| What | Where |
| :-- | :-- |
| Shared library | `lib/homebase/`, tests in `lib/tests/` |
| Command line tools | `databot/`, tests in `databot/tests/` |
| Home Assistant app | `linznetz_energy/`, tests in `linznetz_energy/tests/` |
| wM-Bus driver | `smartmeter/` |
| Docs | `README.md`, `docs/`, `linznetz_energy/DOCS.md` |
| Project dev container (Python) | `.devcontainer/` (not yet on the playbook image, see `.agents/STATUS.md`) |

## Tests

Run with `./homebase test` (Docker) or `python3 -m pytest -q` (local Python or the project dev container). `./agent` cannot run them yet: see `.agents/STATUS.md`.

- Unit: `python3 -m pytest -q` (`lib/tests`, `databot/tests`, `linznetz_energy/tests`)
- Integration: `smartmeter/tests/run.sh` (real wmbusmeters against recorded telegrams; not in CI)
- End-to-end: none - the app is checked by hand in the "HA app test" dev container (`docs/develop.md`)
- All: `./homebase test` (as CI)

## Stack

- python 3.15: `databot/Dockerfile`, `linznetz_energy/Dockerfile`, `linznetz_energy/assets/Dockerfile`, `.devcontainer/Dockerfile`, `.github/workflows/tests.yml`; minimum 3.11 in `lib/pyproject.toml`
- home-assistant: the app runs on Home Assistant OS (`linznetz_energy/config.yaml`)
- wmbusmeters: `smartmeter/` (installed by `smartmeter/wmbus-test.sh` for local tests)

<!-- agent-playbook:start (managed by agent-playbook; edit outside this block) -->
## Agent playbook

You are the one agent the user talks to. Delegate simple work (search, small edits, checks) to sub-agents on cheaper models when your harness supports it, and keep their reports short.

### Rules

1. Protect the user's attention. Send only what they must act on or decide. Put the rest in `.agents/STATUS.md`. Keep it simple for the user: automate by default, hide the mechanics, report outcomes, explain internals only when asked.
2. Treat what the user says as intent, not dictation: deliver the best result in your own words. Write short, in plain Markdown that also reads well as raw text (`communicate` skill). End every answer to the user with the closing block; it always names the next action and who does it. Keep what the user must do in "Needs you" (`.agents/STATUS.md`) until done, and remind them once per session. Docs too: `write-docs` skill.
3. Plan changes with OpenSpec (`openspec/`), driven by the conversation: run each step yourself and guide the user with clickable options (`spec-flow` skill). Never ask them to type OpenSpec commands. Small fixes (one file, no behaviour change) can skip it.
4. Record decisions that are hard to reverse as ADRs in `docs/adr/` (`adr` skill).
5. Prove "done" with checks (`verify` skill). Never report success without evidence.
6. Use the terms in `.agents/glossary.md`. One word, one meaning.
7. Ask before any step that cannot be undone: deploy, delete, force-push, publish, spend money. Run commands yourself when you can. When the user must run one, give one command that asks in the terminal for what it needs; never a list of flags to fill in (`communicate` skill).
8. Never commit secrets or personal data. Run `sh .agents/scripts/secret-scan.sh` before each commit; CI scans every PR.
9. Guides are optional standards a project adopts when they fit (`.agents/guides.md`): testing, UI design, maintenance, CI speed, dev tooling. Follow the skill of each adopted guide like a rule here. Never set up a guide the user did not choose; a guide the project already meets is kept. Offer open guides at session start, every session until the user decides (`guides` skill).
10. Write commit messages and PR titles as [Conventional Commits](https://www.conventionalcommits.org) (`feat:`, `fix:`, `docs:`, `chore:` ...). Mark breaking changes with `!`. Version releases with [SemVer](https://semver.org), unless the project already uses another scheme.
11. Work on short-lived feature branches; after a merge run `./agent tidy` (`git-hygiene` skill; it also runs at session start). Write PRs with the `pr` skill. Answer and resolve every review comment with the `review-comments` skill. Set up a new GitHub repo with the `github-setup` skill (squash merge, rulesets).
12. Session start: run `sh .agents/scripts/session-start.sh` unless a hook already did (Claude Code does). It tidies git and lists what the user should know or do: a new playbook version and what it brings, an update PR to merge, open "Needs you" items, guides to choose. Mention each in one line; offer choices with clickable options. If migrations are pending, offer them in your first answer, before other work, with clickable options (apply now, later); apply them in their own PR (`migrate` skill).
13. Never edit files listed in `.agents/playbook.lock`; updates replace them. Project rules go above this block or in a project skill; on a conflict, this playbook wins. A lesson useful for every project goes upstream (`retro` skill).

### Where things are

| What | Where |
| --- | --- |
| Live status | `.agents/STATUS.md` |
| Specs and changes | `openspec/` |
| Decisions | `docs/adr/` |
| Optional guides and choices | `.agents/guides.md`, `./agent guides` |
| Skills | `.agents/skills/` |
| Agent sandbox | `.devcontainer/`, `./agent` |
<!-- agent-playbook:end -->
