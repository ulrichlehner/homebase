#!/bin/sh
# Lists CI checks that run on pull requests but are not required on the default branch, so a PR could
# merge while they are red or still running. Works for any language: it reads GitHub's check runs,
# not the build files. Prints nothing when all are required, or without gh, a login or a GitHub remote.
#
#   sh .agents/scripts/required-checks.sh            names, one per line
#   sh .agents/scripts/required-checks.sh --daily    the same, at most once a day (session start)
set -eu
# CI jobs from workflows; not CodeQL default setup (Analyze jobs), which reports to the Security tab.
GATES='.check_runs[] | select(.app.slug == "github-actions" and .conclusion != "skipped" and (.name | startswith("Analyze (") | not)) | .name'
command -v gh >/dev/null 2>&1 || exit 0
if [ "${1:-}" = --daily ]; then
  stamp="$(git rev-parse --git-dir 2>/dev/null || echo .git)/agent-playbook-checks-checked"
  [ "$(sed -n 1p "$stamp" 2>/dev/null)" = "$(date +%Y-%m-%d)" ] && exit 0
  date +%Y-%m-%d > "$stamp" 2>/dev/null || true
fi
branch="$(gh api 'repos/{owner}/{repo}' --jq .default_branch 2>/dev/null)" || exit 0
required="$(gh api "repos/{owner}/{repo}/rules/branches/$branch" \
  --jq '.[] | select(.type=="required_status_checks") | .parameters.required_status_checks[].context' 2>/dev/null || true)"
# Check runs of the last 5 PRs that ran any: bot PRs often run none.
ran=""
for sha in $(gh api 'repos/{owner}/{repo}/pulls?state=all&per_page=5' --jq '.[].head.sha' 2>/dev/null || true); do
  ran="$ran
$(gh api "repos/{owner}/{repo}/commits/$sha/check-runs" --jq "$GATES" 2>/dev/null || true)"
done
printf '%s\n' "$ran" | grep . | sort -u | while IFS= read -r name; do
  printf '%s\n' "$required" | grep -qxF "$name" || echo "$name"
done
