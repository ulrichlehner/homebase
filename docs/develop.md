# Develop

## Repository layout

| Folder | Content |
| :-- | :-- |
| **`lib/homebase/`** | The shared library (Python package `homebase`): `portal`, `readings`, `disaggregate`, `fusion`, `livearchive`, `hass`. No command line, no app specifics. |
| **`databot/`** | The command line tools: `databot.py`, `render.py` (charts), `reconstruct.py` (chart OCR), `ha_spike.py` (HA import test). |
| **`linznetz_energy/`** | The Home Assistant app: `app/main.py` (main loop), `app/web.py` (its page in HA), `config.yaml`, docs, assets. |
| **`smartmeter/`** | The wM-Bus driver and MQTT discovery for the radio readings of the meter. |

Both images install the library from `lib/`. They are built from the repository root (`databot/Dockerfile`, `linznetz_energy/Dockerfile`).

Each folder has its tests next to it: `lib/tests/`, `databot/tests/`, `linznetz_energy/tests/`. `pytest.ini` puts the three source folders on the import path.

## Tests

Without a local Python, run the tests in the container against the working tree:

```bash
./homebase test     # all tests, as in CI
./homebase shell    # a shell in the same container
```

With a local Python:

```bash
python3 -m venv .venv && .venv/bin/pip install -e lib -r databot/requirements-dev.txt
.venv/bin/python -m pytest
EXPORT_DIR=data/databot .venv/bin/python databot/databot.py -c .env -d csv
EXPORT_DIR=data/databot LOGLEVEL=DEBUG .venv/bin/python databot/render.py
```

## Dev container

Open the repository in VS Code and run "Dev Containers: Reopen in Container", or run `./agent`. Both use the same container, built on the agent playbook image. You get:

- Python 3.15 with all dependencies, and `pytest` in the Testing view.
- tesseract and shellcheck.
- git, GitHub and Claude Code, with logins that survive rebuilds.
- The host's Docker, so `./homebase …` and the tasks in `.vscode/tasks.json` work unchanged.

Use an absolute `DATA_DIR` in `.env` there. A `~` would expand to the container's home.

## Test the app in Home Assistant

The second container, "HA app test" (`.devcontainer/ha-app`), runs the Supervisor and Home Assistant in Docker on your computer. It follows Home Assistant's [app testing guide](https://contributors.home-assistant.io/apps/guides/testing/).

1. Run the task **HA app: Start Home Assistant**. Open <http://localhost:7123/> and go through the onboarding.
2. Run the task **HA app: Install dev app**. It installs "LINZ NETZ Energy (dev)", built from the working tree.
3. After a change, run the task **HA app: Rebuild and start dev app**.

The store also lists "LINZ NETZ Energy", which downloads the published image. This container has no meter radio and no AppArmor. The portal works with your login.
