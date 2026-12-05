#!/bin/sh
# CI times (ci-speed skill, agent-playbook ADR 0045), for any language: reads GitHub Actions run times, not build files.
# Compares the median wall time of the newest 10 successful runs of each workflow and event with the 30 before.
# Prints one "- " line per workflow that got slower (50 % and 1 min or more) or is over the budget, or nothing.
# The budget is 10 min, or the number in a "CI budget: <n> min" line of AGENTS.md.
#
#   sh .agents/skills/ci-speed/ci-time.sh                 slower or over budget
#   sh .agents/skills/ci-speed/ci-time.sh --report        every workflow: median now and before
#   sh .agents/skills/ci-speed/ci-time.sh --from FILE     read "<seconds> <workflow (event)>" lines, newest first
set -eu
mode=due; data=""
case "${1:-}" in
  --report) mode=report ;;
  --from) data="${2:?usage: ci-time.sh --from FILE}" ;;
  "") ;;
  *) sed -n '7,9p' "$0"; exit 2 ;;
esac
budget="$(sed -n 's/^CI budget: \([0-9][0-9]*\) min.*/\1/p' AGENTS.md 2>/dev/null | head -n 1)"

if [ -z "$data" ]; then
  command -v gh >/dev/null 2>&1 || exit 0
  data="$(mktemp)"; trap 'rm -f "$data"' EXIT
  # Three API calls: wall time of the last 300 successful runs, from start to their last update.
  for page in 1 2 3; do
    gh api "repos/{owner}/{repo}/actions/runs?status=success&per_page=100&page=$page" --jq '.workflow_runs[]
      | "\((.updated_at | fromdateiso8601) - (.run_started_at | fromdateiso8601)) \(.name) (\(.event))"' 2>/dev/null || break
  done > "$data"
fi

awk -v mode="$mode" -v budget="${budget:-10}" '
  function median(key, from, to,   i, j, n, v, a) {
    n = 0
    for (i = from; i <= to && i <= count[key]; i++) a[++n] = t[key, i]
    for (i = 2; i <= n; i++) { v = a[i]; for (j = i - 1; j >= 1 && a[j] > v; j--) a[j + 1] = a[j]; a[j + 1] = v }
    if (n == 0) return -1
    return (n % 2) ? a[(n + 1) / 2] : (a[n / 2] + a[n / 2 + 1]) / 2
  }
  function human(s) { return (s >= 60) ? sprintf("%dm%02ds", s / 60, s % 60) : sprintf("%ds", s) }
  $1 ~ /^[0-9]+$/ {
    key = $0; sub(/^[0-9]+ /, "", key)
    if (!(key in count)) order[++keys] = key
    t[key, ++count[key]] = $1
  }
  END {
    for (k = 1; k <= keys; k++) {
      key = order[k]
      now = median(key, 1, 10); before = (count[key] >= 20) ? median(key, 11, 40) : -1
      if (mode == "report") {
        printf "%s: %s now", key, human(now)
        if (before >= 0) printf ", %s before", human(before)
        printf " (%d runs)\n", count[key]
        continue
      }
      if (count[key] < 5) continue
      if (before > 0 && now >= before * 1.5 && now - before >= 60)
        printf "- slow CI: %s takes %s, was %s\n", key, human(now), human(before)
      else if (key ~ /\((pull_request|pull_request_target|merge_group)\)$/ && now > budget * 60)
        printf "- slow CI: %s takes %s, over the %d min budget\n", key, human(now), budget
    }
  }' "$data"
