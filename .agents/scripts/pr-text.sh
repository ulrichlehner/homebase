#!/bin/sh
# Check a PR title and description against the pr skill (ADR 0049). The pr-text workflow runs it on every PR.
#
#   PR_TITLE="feat: add login" PR_BODY="$(cat body.md)" sh .agents/scripts/pr-text.sh
#
# Title: a Conventional Commit, at most 72 characters (it becomes the squash commit).
# Body: the sections of .github/pull_request_template.md, each filled in:
# "## Why", "## What changes", "## Checks", and the closing lines "Result:" and "Next:".
# HTML comments (the template's hints) do not count as content.
# Short and plain, like a reply (communicate skill): Why max 3 lines and 60 words; What changes max 7
# one-line bullets of max 25 words; Checks lines max 25 words; max 30 lines in all. Exit 1 with one line per problem.
set -eu
title="${PR_TITLE:-}"
types='feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert'
fail=0
bad() { printf 'FAIL  %s\n' "$1"; fail=1; }

printf '%s\n' "$title" | grep -Eq "^($types)(\([a-z0-9._/-]+\))?!?: [^ ]" \
  || bad "title is not a Conventional Commit: '$title' (use <type>(<scope>)?: <summary>, type one of $types)"
[ "${#title}" -le 72 ] || bad "title has ${#title} characters (max 72)"

# The body without carriage returns and without HTML comments, also comments over several lines.
body="$(printf '%s\n' "${PR_BODY:-}" | tr -d '\r' | awk '
  { line = $0; out = "" }
  { while (length(line)) {
      if (c) { i = index(line, "-->"); if (!i) { line = ""; break } line = substr(line, i + 3); c = 0 }
      else { i = index(line, "<!--"); if (!i) { out = out line; line = ""; break }
             out = out substr(line, 1, i - 1); line = substr(line, i + 4); c = 1 } }
    print out }')"

# section <heading>: prints the lines under "## <heading>" up to the next heading or "---".
section() {
  printf '%s\n' "$body" | awk -v h="## $1" '
    $0 == h { on = 1; next }
    on && (/^#/ || /^---[[:space:]]*$/) { exit }
    on { print }'
}
for h in "Why" "What changes" "Checks"; do
  if ! printf '%s\n' "$body" | grep -qx "## $h"; then bad "section '## $h' is missing"
  # Content: a line with a letter or digit; a lone "-" from the template does not count.
  elif ! section "$h" | grep -q '[[:alnum:]]'; then bad "section '## $h' is empty"
  fi
done
# Short enough to take in at once (communicate skill). Lines inside <details> and the
# "Depends on" and "Migration:" lines do not count. Limits: see the header.
limits="$(printf '%s\n' "$body" | awk '
  function words(s,  a) { return split(s, a, /[ \t]+/) - (s ~ /^[ \t]/) }
  /<details/ { d = 1 } /<\/details>/ { d = 0; next } d { next }
  /^## / { sec = substr($0, 4); on = 1; next }
  /^---[ \t]*$/ { sec = "" ; next }
  /^Next:/ { on = 0 }
  !on || /^[ \t]*$/ || /^(Depends on|Migration:)/ { next }
  { total++ }
  sec == "Why" { why++; ww += words($0) }
  sec == "What changes" && /^[-*] / { nb++; if (words($0) > 26) print "a bullet under What changes has " words($0) - 1 " words (max 25): " substr($0, 1, 50) "..." }
  sec == "What changes" && !/^[-*] / && !/^Risk:/ { print "What changes: use one-line bullets, not paragraphs: " substr($0, 1, 50) "..." }
  sec == "Checks" && words($0) > 26 { print "a line under Checks has " words($0) - 1 " words (max 25): " substr($0, 1, 50) "..." }
  END {
    if (why > 3) print "Why has " why " lines (max 3)"
    if (ww > 60) print "Why has " ww " words (max 60)"
    if (nb > 7) print "What changes has " nb " bullets (max 7)"
    if (total > 30) print "the description has " total " lines (max 30; move details into <details> or a file)"
  }')"
[ -z "$limits" ] || while IFS= read -r l; do bad "$l"; done <<EOT
$limits
EOT
for k in "Result" "Next"; do
  printf '%s\n' "$body" | grep -Eq "^$k:[[:space:]]*[^[:space:]]" || bad "closing line '$k:' is missing or empty"
done

[ "$fail" -eq 0 ] && echo "pass  PR title and description" \
  || printf '\nFill in .github/pull_request_template.md (pr skill). Edit the PR text: the check runs again.\n'
exit "$fail"
