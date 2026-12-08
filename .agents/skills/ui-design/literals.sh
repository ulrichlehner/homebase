#!/bin/sh
# Lists raw colour literals and raw spacing lengths in UI code outside the token source files (ui-design skill, agent-playbook ADR 0043).
# Spacing = margin, padding, gap, inset (and their -side/-block/-inline forms) with a number and unit. 0, 1px, auto, %, var() and calc() of those pass.
# Exits 1 if it finds any. A line that contains a comment with "token-ok" is allowed.
#
#   sh .agents/skills/ui-design/literals.sh TOKEN_FILE... [-- DIR...]
#   example: sh .agents/skills/ui-design/literals.sh src/styles/tokens.css -- src
set -eu
[ $# -gt 0 ] || { sed -n '4,7p' "$0"; exit 2; }
tokens=""
while [ $# -gt 0 ] && [ "$1" != "--" ]; do tokens="$tokens $1"; shift; done
[ "${1:-}" = "--" ] && shift
[ $# -gt 0 ] || set -- .

# Reads grep -n lines; prints those with a spacing declaration holding a raw length (awk program, not shell).
# shellcheck disable=SC2016
spacing_filter='{
  line = $0; hit = 0
  while (match(line, /(^|[^a-zA-Z-])(margin|padding|gap|row-gap|column-gap|inset)(-[a-z-]+)?[ \t]*:[^;}]*/)) {
    val = substr(line, RSTART, RLENGTH); line = substr(line, RSTART + RLENGTH)
    sub(/^[^:]*:/, "", val)
    gsub(/var\([^()]*(\([^()]*\))?[^()]*\)/, " ", val)
    gsub(/[(),*\/+]/, " ", val)
    n = split(val, t, /[ \t]+/)
    for (i = 1; i <= n; i++)
      if (t[i] ~ /^-?[0-9.]+[a-zA-Z]+$/ && t[i] != "1px" && t[i] != "-1px" && t[i] !~ /^-?0*\.?0+[a-zA-Z]+$/) hit = 1
  }
  if (hit) print
}'

# Greps DIR for the pattern in UI files, skipping vendor and build folders.
scan() {
  grep -rnE "$1" "$2" \
    --include='*.css' --include='*.scss' --include='*.less' --include='*.vue' --include='*.svelte' \
    --include='*.astro' --include='*.jsx' --include='*.tsx' --include='*.html' --include='*.liquid' \
    --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=build --exclude-dir=.git 2>/dev/null || true
}

found=0
for dir in "$@"; do
  colours="$(scan '#[0-9a-fA-F]{3,8}\b|rgba?\(|hsla?\(|oklch\(' "$dir" | grep -vE '&#[0-9]+;|href="#|url\(#' || true)"
  spacing="$(scan '(margin|padding|gap|inset)' "$dir" | awk "$spacing_filter")"
  out="$(printf '%s\n%s\n' "$colours" "$spacing" | grep -v 'token-ok' | grep . || true)"
  for t in $tokens; do
    out="$(printf '%s\n' "$out" | grep -v "^\(\./\)\{0,1\}$t:" || true)"
  done
  [ -n "$out" ] && { printf '%s\n' "$out"; found=1; }
done
[ "$found" -eq 0 ] && echo "literals: no raw colours or spacing outside the token source."
exit "$found"
