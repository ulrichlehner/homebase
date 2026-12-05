#!/bin/sh
# Check a PR title and description against the pr skill (ADR 0049). The pr-text workflow runs it on every PR.
#
#   PR_TITLE="feat: add login" PR_BODY="$(cat body.md)" sh .agents/scripts/pr-text.sh
#
# Title: a Conventional Commit, at most 72 characters (it becomes the squash commit).
# Body: the shape of .github/pull_request_template.md, so a person can scan it (ADR 0049):
# - first, bold summary lines "- **Result:**" and "- **Next:**" (and "- **Needs you:**" if any);
# - "## Why", "## What changes", "## Checks", each filled in; HTML comments (the hints) do not count;
# - What changes: bullets that start with the area in bold ("- **Login:** ...");
# - Checks: bullets that start with the result in bold ("- **Pass:** ...": Pass, Fail, Skipped, Not run).
# A feature (feat, or a breaking "!") needs a line "**Spec:** openspec/changes/<name>" or "**Spec:** none - <reason>":
# no feature code before its OpenSpec proposal (spec-flow skill, ADR 0051).
# Short and plain, like a reply (communicate skill): summary lines and bullets max 25 words; Why max 3 lines
# and 60 words; What changes max 7 bullets; max 30 lines before the footer. Exit 1 with one line per problem.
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
# Format and length. Lines inside <details> do not count. Counting stops at the footer ("---").
limits="$(printf '%s\n' "$body" | awk '
  function words(s,  a) { return split(s, a, /[ \t]+/) - (s ~ /^[ \t]/) }
  function cut(s) { return substr(s, 1, 50) "..." }
  /<details/ { d = 1 } /<\/details>/ { d = 0; next } d { next }
  /^---[ \t]*$/ { done = 1 } done { next }
  /^## / { sec = substr($0, 4); on = 1; next }
  /^- \*\*(Result|Needs you|Next):\*\*/ && sec == "" {
    total++; if (words($0) > 27) print "a summary line has " words($0) - 2 " words (max 25): " cut($0); next }
  !on || /^[ \t]*$/ || /^[-*][ \t]*$/ { next }
  { total++ }
  sec == "Why" { why++; ww += words($0) }
  sec == "What changes" && /^[-*] / {
    nb++; if (words($0) > 26) print "a bullet under What changes has " words($0) - 1 " words (max 25): " cut($0)
    if ($0 !~ /^[-*] \*\*[^*]+\*\*/) print "What changes: start each bullet with the area in bold (- **Login:** ...): " cut($0) }
  sec == "What changes" && !/^[-*] / { print "What changes: use one-line bullets, not paragraphs: " cut($0) }
  sec == "Checks" && /^[-*] / {
    if (words($0) > 26) print "a line under Checks has " words($0) - 1 " words (max 25): " cut($0)
    if ($0 !~ /^[-*] \*\*(Pass|Fail|Skipped|Not run)[:*]/) print "Checks: start each line with the result in bold (- **Pass:** ...): " cut($0) }
  END {
    if (why > 3) print "Why has " why " lines (max 3)"
    if (ww > 60) print "Why has " ww " words (max 60)"
    if (nb > 7) print "What changes has " nb " bullets (max 7)"
    if (total > 30) print "the description has " total " lines (max 30; move details into <details> or a file)"
  }')"
[ -z "$limits" ] || while IFS= read -r l; do bad "$l"; done <<EOT
$limits
EOT
if printf '%s\n' "$title" | grep -Eq "^(feat(\(|!|:)|[a-z]+(\([^)]*\))?!:)"; then
  printf '%s\n' "$body" | grep -Eq '^(- )?(\*\*)?Spec:(\*\*)?.*(openspec/changes/[A-Za-z0-9._/-]+|none - [^[:space:]])' \
    || bad "a feature PR needs a line '**Spec:** openspec/changes/<name>' (its OpenSpec change) or '**Spec:** none - <reason>'"
fi
# The summary comes first: before "## Why".
summary="$(printf '%s\n' "$body" | awk '/^## /{exit} {print}')"
for k in "Result" "Next"; do
  printf '%s\n' "$summary" | grep -Eq "^- \*\*$k:\*\*[[:space:]]*[^[:space:]]" \
    || bad "summary line '- **$k:**' is missing or empty (it goes first, before ## Why)"
done

[ "$fail" -eq 0 ] && echo "pass  PR title and description" \
  || printf '\nFill in .github/pull_request_template.md (pr skill). Edit the PR text: the check runs again.\n'
exit "$fail"
