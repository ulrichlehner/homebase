#!/bin/sh
# Check a reply draft against the communicate skill's format rules (ADR 0046).
# Usage: sh reply-check.sh [file]   (reads stdin without a file)
# Prints one line per problem and exits 1 when it finds any.
set -eu
awk '
function bad(msg) { print "- " msg; fail = 1 }
function words(s,  n, a) { n = split(s, a, /[ \t]+/); if (a[1] == "") n--; return n }
BEGIN { fence = 0; closing = 0; prev = ""; body_lines = 0; body_words = 0; after = 0 }
/^```/ { fence = !fence; prev = $0; next }
fence { prev = $0; next }
{
  line = $0
  if (line ~ /^---[ \t]*$/) {
    if (prev !~ /^[ \t]*$/) bad("line " NR ": no blank line before ---; the line above renders as a heading")
    closing = 1; prev = line; next
  }
  if (line ~ /(→|←|⇒|✓|✔|✗|✘|●|○|◉|◯|•|✅|❌|⬜|☑|⏳|🚀)/) bad("line " NR ": arrow, check mark, dot or emoji marker; use ASCII")
  if (line ~ /<\/?(details|summary|br|div|span|table|b|i|p|sub|sup)[ >\/]/) bad("line " NR ": HTML tag")
  if (line ~ /^#+ /) bad("line " NR ": heading in a reply")
  low = tolower(line)
  if (low ~ /(see|read|check|consult|refer to|look at|follow)( the| our| your)? [`]*(docs?|documentation|readme|manual|release notes|--help|help page)/) bad("line " NR ": sends the user to docs; give the step itself (ADR 0059)")
  if (line ~ /^[ \t]*\|/ && gsub(/\|/, "|", line) > 4) bad("line " NR ": table with more than 3 columns")
  line = $0
  if (line ~ /^(  |\t)+[-*0-9]/) bad("line " NR ": nested list")
  if (closing) {
    if (line ~ /^[ \t]*$/) { prev = line; next }
    if (line ~ /^- \*\*Needs you:\*\*/) { n_needs++ }
    else if (line ~ /^- \*\*Next:\*\*/) { n_next++ }
    else if (line ~ /^- \*\*Links:\*\*/) { n_links++ }
    else if (line ~ /^ *[1-3]\. /) { }
    else after++
    prev = line; next
  }
  if (line !~ /^[ \t]*$/) { body_lines++; body_words += words(line) }
  if (line ~ /^[-*] / && words(line) > 26) bad("line " NR ": bullet over 25 words")
  if (line ~ /^(Needs you|Next|Result|\*\*Needs you|\*\*Next|\*\*Result)/) bad("line " NR ": closing label outside the closing block")
  prev = line
}
END {
  if (body_lines > 15) bad("body has " body_lines " lines (max 15)")
  if (body_words > 150) bad("body has " body_words " words (max 150)")
  if (!closing) bad("no closing block (--- then Needs you / Next / Links)")
  else {
    if (n_next != 1) bad("closing needs exactly one Next line (found " n_next + 0 ")")
    if (n_needs > 1 || n_links > 1) bad("a closing label appears twice")
    if (after) bad(after " line(s) after or inside the closing block that are not Needs you / Next / Links")
  }
  exit fail
}' "${1:--}"
