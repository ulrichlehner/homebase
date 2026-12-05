# Dev container of this project (ADR 0035 upstream): the playbook image (agent tools, gh, gitleaks, zsh) plus
# what the tests and tools of homebase need. Editors and ./agent build this same file.
# Build context is the repository root ("context": ".." in devcontainer.json), so the dependency lists are
# copied from lib/ and databot/ and not listed twice. The sources are not copied in: the workspace is mounted.
FROM ghcr.io/ulrichlehner/agent-playbook/devcontainer:0.32.0

USER root

# - tesseract-ocr: chart OCR (reconstruct), as in databot/Dockerfile
# - libdigest-sha-perl: `shasum`, which ./homebase uses to hash the sources
# - shellcheck: the bash scripts; tzdata: Europe/Vienna
RUN apt-get update \
    && apt-get install -y --no-install-recommends tzdata tesseract-ocr libdigest-sha-perl shellcheck \
    && rm -rf /var/lib/apt/lists/*

# Docker CLI for ./homebase: it talks to the host's Docker (docker-outside-of-docker in devcontainer.json).
COPY --from=docker:cli /usr/local/bin/docker /usr/local/bin/docker

# Python as in the app images (python:3.15-slim), installed by uv as a self-contained build.
COPY --from=ghcr.io/astral-sh/uv:0.13.13 /uv /usr/local/bin/uv
ENV UV_PYTHON_INSTALL_DIR=/opt/python \
    VIRTUAL_ENV=/opt/venv \
    PATH=/opt/venv/bin:$PATH \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Dependencies of the library (from lib/pyproject.toml), the command line tools (+ pytest, pyyaml) and the app
# (paho-mqtt, as in its Dockerfile). The library itself is not installed: PYTHONPATH points at the working tree.
COPY lib/pyproject.toml /tmp/lib/pyproject.toml
COPY databot/requirements.txt databot/requirements-dev.txt /tmp/databot/
RUN uv venv --python 3.15 /opt/venv \
    && python -c "import tomllib; print('\n'.join(tomllib.load(open('/tmp/lib/pyproject.toml','rb'))['project']['dependencies']))" > /tmp/lib-deps.txt \
    && uv pip install --no-cache -r /tmp/lib-deps.txt -r /tmp/databot/requirements-dev.txt "paho-mqtt>=2.1,<3" \
    && rm -rf /tmp/lib /tmp/databot /tmp/lib-deps.txt

# Keep the host user's ids, so files in the project keep their owner (./agent passes them).
ARG UID=1000
ARG GID=1000
RUN agent-user "$UID" "$GID" && chown -R node:node /opt/venv
USER node
