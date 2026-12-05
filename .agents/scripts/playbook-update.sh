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
curl -fsSL "https://raw.githubusercontent.com/$REPO/$latest/install.sh" |
  AGENT_PLAYBOOK_REPO="$REPO" AGENT_PLAYBOOK_REF="$latest" AGENT_NO_INSTALL=1 sh -s -- --no-openspec --skip-workflows > "$report" 2>&1

replaced="$(sed -n '/^Replaced hand edits/,/^[^ ]/p' "$report" | grep '^  - ' || true)"
skipped="$(sed -n '/^Skipped workflow files/,/^---/p' "$report" | grep '^  - ' || true)"
pending="$(sh .agents/skills/migrate/migrate.sh | sed 's|^\.agents/migrations/||; s|\.md$||')"
guides="$(sh .agents/scripts/guides.sh --open 2>/dev/null | sed 's/^- \([^:]*\):.*/\1/' | paste -sd, - | sed 's/,/, /g' || true)"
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
  echo "- Other checks: GitHub holds them on PRs opened by GitHub Actions until someone approves them (\"Approve workflows to run\" on this PR). A push by your agent starts them too."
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
  if [ -n "$pending" ]; then
    echo "Migrations: the new standards need changes to project content. After the merge, your agent offers them at the start of the next session; you approve them:"
    printf '%s\n' "$pending" | sed 's/^/           - /'
  fi
  if [ -n "$guides" ]; then
    echo "Guides:    optional standards not chosen yet ($guides). After the merge, your agent offers them; you pick."
  fi
  if [ -n "$pending" ]; then
    echo "Next:      you merge this PR, then start your agent and approve the migrations."
  else
    echo "Next:      you merge this PR. Nothing else to do."
  fi
} > "$body"

{ echo "update=true"; echo "version=$latest"; } >> "$out"
