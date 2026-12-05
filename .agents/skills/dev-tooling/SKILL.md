---
name: dev-tooling
description: Optional guide. Put every dev tool of the project in the dev container, and give VS Code and Zed the same tasks and debug configs. Use when the guide is adopted or chosen, when you add a tool, build, test or run command, and when a tool is missing on the host.
---

# Dev tooling

Nothing is installed on the host (the developer's own computer). Every dev tool runs in the dev container, a Docker container that holds the project's tools (`.devcontainer/`), and both editors offer the same commands ([playbook ADR 0035](https://github.com/ulrichlehner/agent-playbook/blob/main/docs/adr/0035-dev-container-and-editors.md)). This is a guide: it applies only when the project adopted it (`guides` skill).

## Rules

1. Put every dev tool (runtimes, compilers, linters, CLIs) in `.devcontainer/Dockerfile`. Never on the host. Do not change its `FROM` line; playbook updates set the tag.
2. Run commands in the container: `./agent sh -c '<command>'`. After a change to the Dockerfile: `./agent rebuild`.
3. Give VS Code and Zed the same commands: tasks in `.vscode/tasks.json` and `.zed/tasks.json`, debug configs in `.vscode/launch.json` and `.zed/debug.json`, with the same names. `sh .agents/scripts/editor-check.sh` compares them.
4. Each task calls one script or command. Add build, test and run tasks for the stack.

## Pitfalls

- **Two projects share one dependency volume** when their folders have the same name: Compose derives the project name from the folder. Set `name:` at the top of `compose.yaml`.
- **A dev server answers 403 or is unreachable from another container** (browser tests, audits). By default it listens only on `localhost` inside its own container and may reject unknown host names. Bind it to `0.0.0.0`, and add the host name the other container uses (for example the Compose service name or `host.docker.internal`) to the server's allowed hosts.
- **TLS calls fail in a slim image.** Install `ca-certificates`.
- **Scripts that read host paths** (system fonts, files outside the repo) fail in the container. Take inputs from the repo or a package.
- **Git asks for a password in the container.** The host's SSH agent has no key to forward. Add the key to the host agent, then reopen the container.
- **Compose in the dev container mounts an empty folder** when the workspace sits at a path the host daemon does not know. Mount the workspace at the host path (`${localWorkspaceFolder}`).
- **The editor shows missing types** when dependencies live in a container volume. Trust the checks in the container, or open the editor in the dev container.
- **Settings turn yellow after an editor update**: editors rename settings and extensions drop them. Fix every warning in the editor config files after an update.

## Adopt

1. If `.devcontainer/devcontainer.json` still builds `../.agents/sandbox` (the setup of older playbook versions), replace it with the playbook's `kit/.devcontainer/devcontainer.json`. Keep project settings such as ports and extensions.
2. Copy the editor templates that are missing from `.agents/skills/dev-tooling/templates/` (`vscode/` to `.vscode/`, `zed/` to `.zed/`). Never overwrite a project file.
3. Move every tool the project needs on the host into `.devcontainer/Dockerfile`.
4. Add the project's build, test and run commands as tasks, and its debug setups, in both editors.
5. Run `./agent rebuild`, then the project's checks in the container. The guide's check: `.devcontainer/Dockerfile` and both task files exist, and `editor-check.sh` passes.

In the PR: one line on the tools moved off the host and the editor configs. Note that editors need Docker or Podman.
