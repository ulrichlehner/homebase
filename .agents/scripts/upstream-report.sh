#!/bin/sh
# Report a playbook problem upstream as an issue (retro skill, ADR 0058). The agent runs it on its own.
#
#   sh .agents/scripts/upstream-report.sh find WORDS...     similar issues, open and closed: "#N state title"
#   sh .agents/scripts/upstream-report.sh new TITLE FILE    open an issue with FILE as its body
#   sh .agents/scripts/upstream-report.sh add NUMBER FILE   add FILE as a "seen again" comment
#   sh .agents/scripts/upstream-report.sh check FILE        only the privacy gate
#
# Before it sends, it fails on a secret or a private detail: this project's owner or repo name, the git
# user name or email, any other email, the host name, or an absolute path. Without gh access, or with
# AGENT_PLAYBOOK_REPORTS=link, `new` prints a prefilled issue link for the user instead and exits 0.
set -eu
repo="${AGENT_PLAYBOOK_REPO:-ulrichlehner/agent-playbook}"
mode="${1:-}"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

# Words that would name this project or its people. Words of 3 characters or less are too common to block.
private_words() {
  url="$(git remote get-url origin 2>/dev/null || true)"
  printf '%s\n' "$url" | sed 's#\.git$##' | awk -F'[:/]' 'NF >= 2 { print $(NF - 1); print $NF }' 
  git config user.name 2>/dev/null || true
  git config user.email 2>/dev/null || true
  hostname 2>/dev/null | cut -d. -f1 || true
}

gate() {
  # The playbook's own name and links are fine.
  sed "s#$repo##g; s#agent-playbook##g" "$1" > "$tmp/scan"
  found=""
  private_words | awk 'length($0) > 3' | sort -u > "$tmp/words"
  while IFS= read -r w; do
    grep -qiwF -- "$w" "$tmp/scan" && found="$found\n  - \"$w\" (names this project or a person)"
  done < "$tmp/words"
  grep -qE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' "$tmp/scan" && found="$found\n  - an email address"
  grep -qE '(^|[ "'\''(=])(/(Users|home|root|srv|opt|var|mnt|workspaces?)/|[A-Z]:\\)' "$tmp/scan" && found="$found\n  - an absolute path"
  if [ -n "$found" ]; then
    printf 'upstream-report: not sent. Describe the general case only and remove:%b\n' "$found" >&2
    exit 1
  fi
  if [ -f .agents/scripts/secret-scan.sh ] && ! sh .agents/scripts/secret-scan.sh "$1" >/dev/null 2>&1; then
    echo "upstream-report: not sent. secret-scan found a secret; remove it." >&2
    exit 1
  fi
}

footer() {
  ver="$(awk '$1=="version" {print $2}' .agents/playbook.lock 2>/dev/null || echo unknown)"
  printf '%s\n\n---\n_Reported by an agent in a project that uses agent-playbook %s._\n' "$(cat "$1")" "$ver"
}

can_file() {
  [ "${AGENT_PLAYBOOK_REPORTS:-}" != link ] && command -v gh >/dev/null 2>&1 && gh api "repos/$repo" --silent >/dev/null 2>&1
}

urlencode() { od -An -tx1 -v | tr ' ' '\n' | awk 'NF { h = "0123456789abcdef"
  n = (index(h, substr($1, 1, 1)) - 1) * 16 + index(h, substr($1, 2, 1)) - 1
  if ((n >= 48 && n <= 57) || (n >= 65 && n <= 90) || (n >= 97 && n <= 122) || n == 45 || n == 46 || n == 95 || n == 126)
    printf "%c", n; else printf "%%%s", toupper($1) }'; }

case "$mode" in
  find)
    shift; [ $# -gt 0 ] || { echo "usage: $0 find WORDS..." >&2; exit 2; }
    if command -v gh >/dev/null 2>&1; then
      gh api -X GET search/issues -f q="repo:$repo is:issue $*" -f per_page=8 \
        --jq '.items[] | "#\(.number) \(.state) \(.title)"' 2>/dev/null && exit 0
    fi
    echo "upstream-report: cannot search here; go on with new (the maintainer merges duplicates)." ;;
  check)
    [ -f "${2:-}" ] || { echo "usage: $0 check FILE" >&2; exit 2; }
    footer "$2" > "$tmp/body"; gate "$tmp/body"; echo "upstream-report: clean" ;;
  new)
    [ -n "${2:-}" ] && [ -f "${3:-}" ] || { echo "usage: $0 new TITLE FILE" >&2; exit 2; }
    printf '%s\n' "$2" > "$tmp/title"; gate "$tmp/title"
    footer "$3" > "$tmp/body"; gate "$tmp/body"
    if can_file && url="$(gh api "repos/$repo/issues" -f title="$2" -F body=@"$tmp/body" --jq .html_url 2>/dev/null)"; then
      echo "Reported: $url"
    else
      t="$(printf '%s' "$2" | urlencode)"; b="$(urlencode < "$tmp/body")"
      echo "Not filed (no GitHub access here). Give the user this link in one line; one click opens the issue:"
      echo "https://github.com/$repo/issues/new?title=$t&body=$b"
    fi ;;
  add)
    [ -n "${2:-}" ] && [ -f "${3:-}" ] || { echo "usage: $0 add NUMBER FILE" >&2; exit 2; }
    { printf 'Seen again.\n\n'; cat "$3"; } > "$tmp/in"; footer "$tmp/in" > "$tmp/body"; gate "$tmp/body"
    if can_file && url="$(gh api "repos/$repo/issues/$2/comments" -F body=@"$tmp/body" --jq .html_url 2>/dev/null)"; then
      echo "Reported: $url"
    else
      echo "Not added (no GitHub access here). The issue exists already: nothing for the user to do."
    fi ;;
  *) sed -n '3,11p' "$0"; [ "$mode" = -h ] || [ "$mode" = --help ] ;;
esac
