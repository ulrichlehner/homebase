#!/bin/sh
# Fails when a playbook-managed file was edited by hand (ADR 0028). Managed files are listed in .agents/playbook.lock.
set -eu
lock=.agents/playbook.lock
[ -f "$lock" ] || exit 0
sha() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }
edited=""
while read -r sum path; do
  case "$sum" in version|harness|migrated|guide|github-setup) continue ;; esac
  [ -f "$path" ] && [ "$(sha "$path")" != "$sum" ] && edited="$edited $path"
done < "$lock"
[ -z "$edited" ] && exit 0
echo "These files belong to the agent playbook and are replaced on the next update:"
for f in $edited; do echo "  - $f"; done
echo "Put project rules above the playbook block in AGENTS.md, or in your own skill in .agents/skills/<name>/."
echo "Undo the edit (git checkout -- <file>). If the playbook is wrong there, report it: retro skill, .agents/scripts/upstream-report.sh."
exit 1
