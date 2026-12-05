#!/bin/sh
# Lists raw colour literals in UI code outside the token source files (ui-design skill, agent-playbook ADR 0043).
# Exits 1 if it finds any. A line that ends with a comment containing "token-ok" is allowed.
#
#   sh .agents/skills/ui-design/literals.sh TOKEN_FILE... [-- DIR...]
#   example: sh .agents/skills/ui-design/literals.sh src/styles/tokens.css -- src
set -eu
[ $# -gt 0 ] || { sed -n '3,6p' "$0"; exit 2; }
tokens=""
while [ $# -gt 0 ] && [ "$1" != "--" ]; do tokens="$tokens $1"; shift; done
[ "${1:-}" = "--" ] && shift
[ $# -gt 0 ] || set -- .

found=0
for dir in "$@"; do
  out="$(grep -rnE '#[0-9a-fA-F]{3,8}\b|rgba?\(|hsla?\(|oklch\(' "$dir" \
    --include='*.css' --include='*.scss' --include='*.less' --include='*.vue' --include='*.svelte' \
    --include='*.astro' --include='*.jsx' --include='*.tsx' --include='*.html' --include='*.liquid' \
    --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=build --exclude-dir=.git 2>/dev/null \
    | grep -v 'token-ok' | grep -vE '&#[0-9]+;|href="#|url\(#' || true)"
  for t in $tokens; do
    out="$(printf '%s\n' "$out" | grep -v "^\(\./\)\{0,1\}$t:" || true)"
  done
  [ -n "$out" ] && { printf '%s\n' "$out"; found=1; }
done
[ "$found" -eq 0 ] && echo "literals: no raw colours outside the token source."
exit "$found"
