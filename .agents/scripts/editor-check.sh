#!/bin/sh
# VS Code and Zed offer the same commands (ADR 0035). A command is a task or a debug/launch config: each editor
# starts some things differently (Zed runs a server as a task where VS Code has a launcher), so the check compares
# the set of all commands per editor. A trailing "(...)" that holds an address, for example "(localhost:4321)",
# is ignored: Zed cannot open a browser when a server is ready, so its labels may show where to go.
set -eu
names() { [ -f "$2" ] && grep -o "\"$1\": *\"[^\"]*\"" "$2" | sed 's/.*: *"\(.*\)"/\1/' || true; }
norm() { sed -E 's/ \([^()]*(localhost|127\.0\.0\.1|https?:\/\/|:[0-9]+)[^()]*\)$//' | sort -u; }
vscode="$( { names label .vscode/tasks.json; names name .vscode/launch.json; } | norm)"
# An empty Zed debug list is fine: Zed then uses .vscode/launch.json (see the comment in .zed/debug.json).
zed_debug="$(names label .zed/debug.json)"
[ -n "$zed_debug" ] || zed_debug="$(names name .vscode/launch.json)"
zed="$( { names label .zed/tasks.json; printf '%s\n' "$zed_debug"; } | sed '/^$/d' | norm)"
[ "$vscode" = "$zed" ] && exit 0
echo "VS Code (.vscode/tasks.json, launch.json) and Zed (.zed/tasks.json, debug.json) differ. Give both editors the same commands:"
a="$(mktemp)"; b="$(mktemp)"
printf '%s\n' "$vscode" > "$a"; printf '%s\n' "$zed" > "$b"
diff "$a" "$b" | sed -n 's/^< /  only in VS Code: /p; s/^> /  only in Zed: /p'
rm -f "$a" "$b"
exit 1
