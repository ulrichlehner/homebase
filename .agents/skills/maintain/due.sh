#!/bin/sh
# Maintenance that is due (maintain skill, agent-playbook ADR 0044), for any language: open high or critical security alerts,
# `## Stack` lines in AGENTS.md whose end of life has passed or is less than 6 months away (endoflife.date),
# and CI that got slower or is over its budget (ci-speed skill).
# Prints one "- " line per item, or nothing. Offline, or without gh or a GitHub remote, it skips that part.
# Each part runs only where its guide is adopted (agent-playbook ADR 0047): maintain for alerts and end of life, ci-speed for CI times.
#
#   sh .agents/skills/maintain/due.sh           now
#   sh .agents/skills/maintain/due.sh --daily   at most once a day (session start)
set -eu
api="${AGENT_EOL_API:-https://endoflife.date/api/v1}"
if [ "${1:-}" = --daily ]; then
  stamp="$(git rev-parse --git-dir 2>/dev/null || echo .git)/agent-playbook-maintain-checked"
  [ "$(sed -n 1p "$stamp" 2>/dev/null)" = "$(date +%Y-%m-%d)" ] && exit 0
  date +%Y-%m-%d > "$stamp" 2>/dev/null || true
fi

adopted() { sh .agents/scripts/guides.sh --adopted "$1" 2>/dev/null; }

# Security alerts. Dependabot opens fix PRs where it can; the rest needs an upgrade by hand.
if adopted maintain && command -v gh >/dev/null 2>&1; then
  n="$(gh api 'repos/{owner}/{repo}/dependabot/alerts?state=open&severity=critical,high&per_page=100' --jq length 2>/dev/null || true)"
  case "$n" in
    ''|0|*[!0-9]*) ;;
    *) url="$(gh api 'repos/{owner}/{repo}' --jq .html_url 2>/dev/null || true)"
       echo "- security: $n open high or critical alert(s) ${url:+$url/security/dependabot}" ;;
  esac
fi

# End of life. Lines look like "- nodejs 22: <files>; <guide>".
today="$(date +%Y-%m-%d)"
soon="$(date -d '+183 days' +%Y-%m-%d 2>/dev/null || date -v+183d +%Y-%m-%d 2>/dev/null || echo "$today")"
{ adopted maintain && sed -n '/^## Stack/,/^## /p' AGENTS.md 2>/dev/null; } \
  | sed -n 's/^- \([a-z0-9][a-z0-9._-]*\) \([0-9][0-9A-Za-z._-]*\):.*/\1 \2/p' \
  | while read -r product cycle; do
      eol="$(curl -fsSL --max-time 5 "$api/products/$product/releases/$cycle" 2>/dev/null \
        | tr -d ' \n' | sed -n 's/.*"eolFrom":"\([0-9-]*\)".*/\1/p' || true)"
      [ -n "$eol" ] || continue
      first="$(printf '%s\n%s\n' "$eol" "$soon" | sort | head -n 1)"
      [ "$first" = "$eol" ] || continue
      if [ "$(printf '%s\n%s\n' "$eol" "$today" | sort | head -n 1)" = "$eol" ]; then
        echo "- end of life: $product $cycle since $eol"
      else
        echo "- end of life: $product $cycle on $eol"
      fi
    done

# CI times. GitHub only; prints nothing offline.
if adopted ci-speed; then sh "$(dirname "$0")/../ci-speed/ci-time.sh" 2>/dev/null || true; fi
