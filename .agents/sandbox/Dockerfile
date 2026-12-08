# agent-playbook sandbox: every agent tool lives here, nothing on the host (ADR 0016).
# Used by ./agent (Apple container or Docker) and by .devcontainer/ (Codespaces, VS Code).
# Layer order: what changes least comes first, so a weekly tool update rebuilds only the last layers.
# Versions are pinned, and Dependabot bumps them every week (ADR 0036): the FROM lines and package.json.
# Secret scanner (ADR 0034), from its official image.
FROM ghcr.io/gitleaks/gitleaks:v8.30.1@sha256:c00b6bd0aeb3071cbcb79009cb16a60dd9e0a7c60e2be9ab65d25e6bc8abbb7f AS gitleaks

# Docker official image via the AWS public mirror (no Docker Hub rate limits).
FROM public.ecr.aws/docker/library/node:26-bookworm-slim@sha256:c54438ba7af5c051f986abcbd084d07111a0c442343f3c27941806a4dddcb57c

# Not visible to Dependabot: the weekly self-update bumps these (docs/maintenance.md upstream).
ARG STARSHIP_VERSION=1.28.0
ARG GH_VERSION=2.106.1
ARG UID=1000
ARG GID=1000

RUN apt-get update && apt-get upgrade -y \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git jq less openssh-client ripgrep procps tini unzip \
      zsh zsh-autosuggestions zsh-syntax-highlighting fzf \
 && rm -rf /var/lib/apt/lists/*

COPY --from=gitleaks /usr/bin/gitleaks /usr/local/bin/gitleaks

# GitHub CLI from its release, not Debian's old build (its Go runtime has known CVEs), checked against
# the published checksums.
RUN set -eu; case "$(uname -m)" in x86_64) arch=amd64;; aarch64) arch=arm64;; *) arch="$(uname -m)";; esac; \
    f="gh_${GH_VERSION}_linux_${arch}.tar.gz"; \
    base="https://github.com/cli/cli/releases/download/v${GH_VERSION}"; \
    cd /tmp && curl -fsSLO "$base/$f" && curl -fsSL "$base/gh_${GH_VERSION}_checksums.txt" | grep " $f\$" | sha256sum -c - \
    && tar -xzf "$f" --strip-components=2 -C /usr/local/bin "gh_${GH_VERSION}_linux_${arch}/bin/gh" && rm -f "$f"

# Prompt (ADR 0035): the native release binary, checked against its published checksum.
RUN set -eu; arch="$(uname -m)"; \
    f="starship-${arch}-unknown-linux-musl.tar.gz"; \
    base="https://github.com/starship/starship/releases/download/v${STARSHIP_VERSION}"; \
    cd /tmp && curl -fsSLO "$base/$f" && curl -fsSL "$base/$f.sha256" | sed "s|\$|  $f|" | sha256sum -c - \
    && tar -xzf "$f" -C /usr/local/bin starship && rm -f "$f"

# Shell (ADR 0035): zsh with completion, suggestions, highlighting, fzf and Starship. History stays in the project.
COPY zshrc /etc/zsh/zshrc.agent
COPY starship.toml /etc/starship.toml
COPY agent-user agent-home-init /usr/local/bin/
RUN echo '. /etc/zsh/zshrc.agent' >> /etc/zsh/zshrc && chsh -s /bin/zsh node

# Agent tools at the exact versions in package.json. Late, because they change most often (weekly);
# every layer above stays cached.
COPY package.json /tmp/tools/package.json
RUN npm install -g --no-fund --no-audit $(node -p "Object.entries(require('/tmp/tools/package.json').dependencies).map(([n, v]) => n + '@' + v).join(' ')") \
 && npm cache clean --force && rm -rf /tmp/tools

# Non-root user "node" with the host user's ids (agent-user remaps them).
RUN agent-user "$UID" "$GID" && git config --system --add safe.directory '*'

# Dev containers (VS Code, devcontainer CLI) run this entrypoint as root at each start: it hands the login
# volume to node before the editor writes there. ./agent ignores the label and does the same itself.
LABEL devcontainer.metadata='[{"entrypoint":"/usr/local/bin/agent-home-init"}]'

ENV OPENSPEC_TELEMETRY=0 \
    DISABLE_AUTOUPDATER=1 \
    SHELL=/bin/zsh \
    AGENT_SANDBOX=1

USER node
WORKDIR /work
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["zsh"]
