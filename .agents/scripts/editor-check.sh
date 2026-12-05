#!/bin/sh
# VS Code and Zed offer the same commands (ADR 0035): task labels and debug config names must match.
set -eu
names() { [ -f "$2" ] && grep -o "\"$1\": *\"[^\"]*\"" "$2" | sed 's/.*: *"\(.*\)"/\1/' | sort; }
# An empty Zed debug list is fine: Zed then uses .vscode/launch.json (see the comment in .zed/debug.json).
fail=0
compare() {
  a="$(names "$1" "$2" || true)"; b="$(names "$3" "$4" || true)"
  [ "$a" = "$b" ] && return 0
  [ -z "$b" ] && [ "$4" = .zed/debug.json ] && return 0
  echo "$2 and $4 differ. Give both editors the same commands:"
  printf '%s\n' "$a" > /tmp/editor-a.$$; printf '%s\n' "$b" > /tmp/editor-b.$$
  diff /tmp/editor-a.$$ /tmp/editor-b.$$ | sed -n 's/^< /  only in '"$(basename "$(dirname "$2")")"': /p; s/^> /  only in '"$(basename "$(dirname "$4")")"': /p'
  rm -f /tmp/editor-a.$$ /tmp/editor-b.$$; fail=1
}
compare label .vscode/tasks.json label .zed/tasks.json
compare name .vscode/launch.json label .zed/debug.json
exit "$fail"
