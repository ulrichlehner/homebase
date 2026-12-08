#!/bin/sh
# Update the agent playbook to its latest release (ADR 0025). Used by .github/workflows/playbook-update.yml.
#
#   sh .agents/scripts/playbook-update.sh
#
# Writes GitHub Actions outputs: update=true|false, version.
# Writes the PR body to $RUNNER_TEMP/playbook-update.md. Needs GH_TOKEN for the release lookup.
set -eu

REPO="${AGENT_PLAYBOOK_REPO:-ulrichlehner/agent-playbook}"
out="${GITHUB_OUTPUT:-/dev/stdout}"
body="${RUNNER_TEMP:-/tmp}/playbook-update.md"

# The playbook repo installs its own kit from source (ADR 0031); it never updates from a release.
if [ "${GITHUB_REPOSITORY:-}" = "$REPO" ]; then echo "update=false" >> "$out"; exit 0; fi

current="$(awk '$1=="version" {print $2}' .agents/playbook.lock 2>/dev/null || true)"
latest="$(gh api "repos/$REPO/releases/latest" --jq .tag_name)"
if [ "v${current#v}" = "$latest" ]; then
  echo "update=false" >> "$out"
  echo "::notice::agent-playbook is up to date ($latest)."
  exit 0
fi

report="$(mktemp)"
osver() { sed -n 's/.*"@fission-ai\/openspec": *"\([^"]*\)".*/\1/p' .agents/sandbox/package.json 2>/dev/null; }
os_old="$(osver)"
curl -fsSL "https://raw.githubusercontent.com/$REPO/$latest/install.sh" |
  AGENT_PLAYBOOK_REPO="$REPO" AGENT_PLAYBOOK_REF="$latest" AGENT_NO_INSTALL=1 sh -s -- --no-openspec --skip-workflows > "$report" 2>&1

os_new="$(osver)"
openspec=""
if [ -d openspec ] && [ -f .agents/skills/.openspec-target ] && [ "$os_old" != "$os_new" ]; then openspec="$os_old -> $os_new"; fi
replaced="$(sed -n '/^Replaced hand edits/,/^[^ ]/p' "$report" | grep '^  - ' || true)"
skipped="$(sed -n '/^Skipped workflow files/,/^---/p' "$report" | grep '^  - ' || true)"
# Steps for project content: the sections of .agents/UPDATING.md for versions newer than the old one.
steps="$(awk -v old="${current#v}" '
  function newer(a, b,   x, y, i) { split(a, x, "."); split(b, y, "."); for (i = 1; i <= 3; i++) { if (x[i] + 0 > y[i] + 0) return 1; if (x[i] + 0 < y[i] + 0) return 0 } return 0 }
  /^## / { on = newer($2, old); next } on && /^- /' .agents/UPDATING.md 2>/dev/null || true)"
notes="$(gh api "repos/$REPO/releases/tags/$latest" --jq .body 2>/dev/null | sed 's/^#/###/' || true)"

{
  echo "Updates the agent playbook from ${current:-unknown} to $latest. [All changes](https://github.com/$REPO/compare/v${current#v}...$latest)."
  echo
  echo "## Release notes"
  echo
  echo "${notes:-See https://github.com/$REPO/releases/tag/$latest}"
  echo
  echo "## Checks"
  echo
  echo "- Installer run with \`--no-openspec --skip-workflows\` -> pass"
  echo "- Other checks: GitHub holds them on PRs opened by GitHub Actions. Your agent approves them at its next session start."
  echo
  echo "---"
  echo "Result:    the playbook files match $latest."
  if [ -n "$replaced" ]; then
    echo "Note:      these playbook files had hand edits, now replaced (see the diff). Project rules belong above the playbook block in AGENTS.md or in your own skill:"
    printf '%s\n' "$replaced" | sed 's/^  - /           - /'
  fi
  if [ -n "$skipped" ]; then
    echo "Workflows: the Actions token cannot change workflow files. Your agent finishes this PR at the next session start (it runs \`./agent update\` on this branch and pushes), or run it yourself:"
    printf '%s\n' "$skipped" | sed 's/^  - /           - /'
  fi
  if [ -n "$openspec" ]; then
    echo "OpenSpec:  the sandbox moves OpenSpec $openspec. Your agent refreshes its skills at the next session start (it runs \`./agent update\` on this branch and pushes), or run it yourself."
  fi
  if [ -n "$steps" ]; then
    echo "After updating: steps for the project's own content. Your agent does them in its next session, in their own PR:"
    printf '%s\n' "$steps" | sed 's/^/           /'
  fi
  echo "Next:      you merge this PR. Nothing else to do."
} > "$body"

{ echo "update=true"; echo "version=$latest"; } >> "$out"
