#!/bin/sh
# Checks docs against the write-docs limits (ADR 0029) and the dash rule (ADR 0054). Prints file:line for each problem; exits 1 if any.
#
#   sh .agents/scripts/docs-check.sh [files...]     default: README.md and docs/**/*.md (not docs/adr)
set -eu
MAX_README=100   # lines
MAX_WORDS=30     # words per sentence (aim for 20)
EM="$(printf '\342\200\224')"; EN="$(printf '\342\200\223')"   # em-dash, en-dash (ADR 0054)

if [ $# -eq 0 ]; then
  set -- README.md
  [ -d docs ] && for f in $(find docs -name '*.md' -not -path 'docs/adr/*' | sort); do set -- "$@" "$f"; done
fi

fail=0
for f in "$@"; do
  [ -f "$f" ] || continue
  if [ "$(basename "$f")" = README.md ] && [ "$(wc -l < "$f")" -gt "$MAX_README" ]; then
    echo "$f: $(wc -l < "$f") lines (max $MAX_README). Keep essentials; move details to docs/ and link them."; fail=1
  fi
  # Prose only: skip code blocks, tables, headings, HTML, front matter. Drop link targets and inline code.
  out="$(awk -v max="$MAX_WORDS" -v f="$f" -v em="$EM" -v en="$EN" '
    /^```/ { code = !code; next }
    code || /^\|/ || /^#/ || /^</ || /^---/ || /^[[:space:]]*$/ { next }
    {
      line = $0
      gsub(/\]\([^)]*\)/, "]", line); gsub(/`[^`]*`/, "x", line)
      if (index(line, em) || index(line, " " en " ")) print f ":" NR ": em-dash or spaced en-dash. Use a period, comma, colon or parentheses (write-docs, Sound human)."
      n = split(line, s, /[.!?:;]( |$)/)
      for (i = 1; i <= n; i++) { w = split(s[i], t, /[[:space:]]+/); if (w > max) { print f ":" NR ": sentence with " w " words (max " max "). Split it."; break } }
    }' "$f")"
  [ -n "$out" ] && { printf '%s\n' "$out"; fail=1; }
done
exit "$fail"
