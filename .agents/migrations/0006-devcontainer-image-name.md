---
id: 0006
title: Dev container image name
check: ! grep -q agent-playbook-sandbox .devcontainer/Dockerfile
---

# 0006 Dev container image name

The playbook image is now `ghcr.io/ulrichlehner/agent-playbook/devcontainer` (ADR 0037 upstream). Playbook updates rewrite the usual `FROM` line.

## Do

1. If `.devcontainer/Dockerfile` still names `agent-playbook-sandbox`, change it to `ghcr.io/ulrichlehner/agent-playbook/devcontainer:<version>`, with the version from `.agents/playbook.lock`.
2. Replace the old name in any other project file that uses it (CI, docs).

## Check

`.devcontainer/Dockerfile` no longer names `agent-playbook-sandbox`.

## In the PR

One line: dev container image renamed.
