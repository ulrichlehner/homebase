#!/bin/sh
# Flags open PRs that a merge into the base branch left in conflict (workflow pr-conflicts.yml).
# A PR goes stale after it was reported ready when another PR merges first. Nobody notices until
# the user tries to merge. This labels it "conflict" and comments once, so the agent that owns it
# is woken (PR subscriptions, session start) and merges the base. The label goes once it is clean.
# A clean PR whose "dependencies" check failed (it waited for a PR that has merged since) gets that
# check re-run, so nobody presses "Update branch" for it. An out-of-date branch alone never blocks:
# github-setup does not require branches to be up to date, and a push by this token would start no CI.
#
#   GH_TOKEN=... GITHUB_REPOSITORY=owner/repo sh .agents/scripts/pr-conflicts.sh [PR number ...]
#   No number: every open PR. TRIES and WAIT tune the wait for GitHub's mergeability check.
#   DRY_RUN=1 prints what it would do and changes nothing.
set -eu
repo="${GITHUB_REPOSITORY:?}"
tries="${TRIES:-6}"; wait="${WAIT:-5}"
# shellcheck disable=SC2046 # PR numbers, one word each
[ $# -gt 0 ] || set -- $(gh api "repos/$repo/pulls?state=open&per_page=100" --jq '.[].number')
for n in "$@"; do
  # GitHub computes mergeability after a push: "unknown" until it is done.
  i=0
  while :; do
    state="$(gh api "repos/$repo/pulls/$n" --jq '"\(.mergeable_state) \(.base.ref) \([.labels[].name] | index("conflict") != null) \(.head.sha)"')" || state=""
    case "$state" in unknown* | null*) ;; *) break ;; esac
    i=$((i + 1)); [ "$i" -lt "$tries" ] || break
    sleep "$wait"
  done
  [ -n "$state" ] || continue
  # shellcheck disable=SC2086 # four words
  set -- $state; ms="$1"; base="$2"; labelled="$3"; sha="${4:-}"
  if [ "$ms" = dirty ] && [ "$labelled" = false ]; then
    [ -n "${DRY_RUN:-}" ] && { echo "#$n: conflict, would label"; continue; }
    gh api -X POST "repos/$repo/issues/$n/labels" -f 'labels[]=conflict' >/dev/null
    gh api -X POST "repos/$repo/issues/$n/comments" -f body="This PR now conflicts with \`$base\`. Merge \`$base\` into the branch, resolve the conflict, run the checks and push; the label goes when it is clean." >/dev/null
    echo "#$n: conflict, labelled"
  elif [ "$ms" != dirty ] && [ "$ms" != unknown ] && [ "$labelled" = true ]; then
    [ -n "${DRY_RUN:-}" ] && { echo "#$n: clean, would remove label"; continue; }
    gh api -X DELETE "repos/$repo/issues/$n/labels/conflict" >/dev/null
    echo "#$n: clean, label removed"
  fi
  # A failed dependencies check is stale once the PR it waited for merged: run it again.
  [ "$ms" = dirty ] || [ -z "$sha" ] && continue
  job="$(gh api "repos/$repo/commits/$sha/check-runs?check_name=dependencies" \
    --jq '[.check_runs[] | select(.app.slug == "github-actions")] | max_by(.started_at) | select(.conclusion == "failure") | .id')" || continue
  [ -n "$job" ] || continue
  # Only when every PR it depends on is closed now; else it would fail again.
  body="$(gh api "repos/$repo/pulls/$n" --jq '.body // ""')" || continue
  PR_BODY="${body:-none}" sh "$(dirname "$0")/pr-dependencies.sh" >/dev/null 2>&1 || continue
  [ -n "${DRY_RUN:-}" ] && { echo "#$n: would re-run the dependencies check"; continue; }
  gh api -X POST "repos/$repo/actions/jobs/$job/rerun" >/dev/null && echo "#$n: dependencies check re-run"
done
