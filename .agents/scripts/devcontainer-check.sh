#!/bin/sh
# devcontainer-check.sh: start the dev container the way VS Code does (devcontainer CLI, with its features) and
# check what the editor needs first: the editor's user (remoteUser, default node) can write its home (~/.vscode-server), and the host's Docker
# answers when a feature asks for it. "Done" for a .devcontainer/ change means this passed (verify skill).
# Runs on the host or in CI, where Docker is; needs npx. In CI (a throwaway machine) the login volume first gets
# another owner, as on a machine where an older playbook or another user created it.
set -eu
CLI="${DEVCONTAINER_CLI:-npx -y @devcontainers/cli@0.92.0}"
VOLUME=agent-home
cfg=.devcontainer/devcontainer.json
[ -f "$cfg" ] || { echo "devcontainer-check: no $cfg here"; exit 1; }
command -v docker >/dev/null 2>&1 || { echo "devcontainer-check: needs Docker on this machine"; exit 1; }

if [ -n "${CI:-}" ]; then
  image="$(sed -n 's/^FROM \([^ ]*\).*/\1/p' .devcontainer/Dockerfile 2>/dev/null | tail -n 1)"
  docker run --rm -u 0 -v "$VOLUME:/v" --entrypoint sh "${image:-debian:bookworm-slim}" \
    -c 'mkdir -p /v/.config && chown -R 501:20 /v'
fi

log="$(mktemp)"
# shellcheck disable=SC2086
$CLI up --workspace-folder . --remove-existing-container >"$log" 2>&1 || { tail -40 "$log"; rm -f "$log"; exit 1; }
rm -f "$log"
# The editor's user: remoteUser in devcontainer.json (JSONC: lines that start with // are comments), else node.
user="$(grep -v '^[[:space:]]*//' "$cfg" | sed -n 's/.*"remoteUser"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
user="${user:-node}"
# shellcheck disable=SC2016 # expands in the container
probe='test "$(id -un)" = '"$user"' && mkdir -p "$HOME/.vscode-server/bin" && touch "$HOME/.vscode-server/.check" && echo "home: writable"'
grep -q 'docker-outside-of-docker\|docker-in-docker' "$cfg" && probe="$probe && docker ps >/dev/null && echo 'docker: answers'"
# shellcheck disable=SC2086
$CLI exec --workspace-folder . sh -c "$probe"
echo "devcontainer-check: the dev container starts like the editor"
