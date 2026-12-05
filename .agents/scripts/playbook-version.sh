#!/bin/sh
# Installed agent-playbook version, the latest release and pending migrations, in one line.
#
#   sh .agents/scripts/playbook-version.sh            e.g. "agent-playbook 0.17.0 (latest 0.19.0, 3 migrations pending)"
#   sh .agents/scripts/playbook-version.sh --outdated  print only when an update or a migration is due, every session
#                                                      until it is done; asks GitHub at most once a day (session start)
#   sh .agents/scripts/playbook-version.sh --news      what the newer releases bring: up to 5 "- " lines
# Needs only curl; jq adds the notes of every release in between. Offline: the latest release shows as unknown.
set -eu
repo="ulrichlehner/agent-playbook"
mode="${1:-}"
installed="$(awk '$1=="version" {print $2}' .agents/playbook.lock 2>/dev/null || true)"
pending="$(sh .agents/skills/migrate/migrate.sh 2>/dev/null | grep -c . || true)"

# Cache: line 1 the day of the last check, line 2 the latest version, then its news lines.
cache="$(git rev-parse --git-dir 2>/dev/null || echo .git)/agent-playbook-latest"
today="$(date +%Y-%m-%d)"

# Release notes (release-please) to "- scope: text" lines, without links.
news_lines() {
  sed -n 's/^[*-] //p' | sed 's/\*\*\([^*]*\):\*\* */\1: /; s/ *(\[[^]]*\]([^)]*))//g; s/\*\*//g; s/^/- /' | awk '!seen[$0]++' | head -n 5
}

refresh() {
  json="$(curl -fsSL --max-time 5 "https://api.github.com/repos/$repo/releases?per_page=20" 2>/dev/null || true)"
  [ -n "$json" ] || return 0
  latest="$(printf '%s\n' "$json" | sed -n 's/.*"tag_name": *"v\{0,1\}\([^"]*\)".*/\1/p' | head -n 1)"
  [ -n "$latest" ] || return 0
  if command -v jq >/dev/null 2>&1; then
    news="$(printf '%s\n' "$json" | jq -r --arg v "${installed:-0}" '
      def ver: ltrimstr("v") | split(".") | map(tonumber? // 0);
      .[] | select((.draft | not) and (.prerelease | not)) | select((.tag_name | ver) > ($v | ver)) | .body' 2>/dev/null | news_lines || true)"
  else
    news="$(printf '%s\n' "$json" | sed -n 's/.*"body": *"\(.*\)".*/\1/p' | head -n 1 \
      | awk '{ gsub(/\\r/, ""); gsub(/\\n/, "\n"); print }' | news_lines || true)"
  fi
  { printf '%s\n%s\n' "$today" "$latest"; [ -n "$news" ] && printf '%s\n' "$news"; } > "$cache" 2>/dev/null || true
}

if [ -z "$mode" ] || [ "$(sed -n 1p "$cache" 2>/dev/null)" != "$today" ]; then refresh; fi
latest="$(sed -n 2p "$cache" 2>/dev/null || true)"

newer=0
case "$installed" in [0-9]*) ;; *) [ -n "$latest" ] && newer=1 ;; esac  # old installs may record a ref like "main"
if [ -n "$latest" ] && [ "$latest" != "$installed" ] \
  && [ "$(printf '%s\n%s\n' "$installed" "$latest" | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1)" = "$latest" ]; then
  newer=1
fi

if [ "$mode" = --news ]; then
  [ "$newer" -eq 1 ] && sed -n '3,$p' "$cache" 2>/dev/null
  exit 0
fi
[ "$mode" = --outdated ] && [ "$newer" -eq 0 ] && [ "$pending" -eq 0 ] && exit 0

if [ -z "$latest" ]; then state="latest unknown"
elif [ "$newer" -eq 1 ]; then state="latest $latest, update with ./agent update"
else state="latest"; fi
breaking="$(sh .agents/skills/migrate/migrate.sh --breaking 2>/dev/null | grep -c . || true)"
case "$pending" in 0) mig="no migrations pending" ;; 1) mig="1 migration pending" ;; *) mig="$pending migrations pending" ;; esac
[ "${breaking:-0}" -gt 0 ] && mig="$mig, $breaking breaking"
printf 'agent-playbook %s (%s, %s)\n' "${installed:-not installed}" "$state" "$mig"
