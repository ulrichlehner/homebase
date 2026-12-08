#!/bin/sh
# Stop hook, wired in .claude/settings.json and .codex/hooks.json.
#
# When the agent is about to end its turn and the branch's open PR has a failed or
# running check, a merge conflict or a review thread with no reply, it keeps the agent working: "Ready means green" (pr skill) as a
# sentence lost to the harness's "done" default. It blocks once per head commit
# and check state, so an agent that cannot fix a check is not held in a loop.
# Silent when green, with no PR, or without gh. REST only: some cloud sessions refuse
# GraphQL, so `gh pr view` and `gh pr checks` fail there.
#
#   before-stop.sh          hook mode: reads the hook payload on stdin
#   before-stop.sh --list   one line per open PR with a failed check, a merge conflict or an unanswered thread
#   before-stop.sh --check [<number>...]  before you call a PR ready, in any harness: exit 1 while a check of the
#                           given PRs (default: the branch's PR) fails or runs, one conflicts, or a review
#                           thread has no reply (review-replies.sh). One line per PR.
#                           Hooks may not run at all, for example when the session starts above the repo.

command -v gh >/dev/null 2>&1 || exit 0
here="$(cd "$(dirname "$0")" && pwd)"

# "failed <names>", "pending <names>" or "green" for a commit. Per check name only the
# newest run counts: a cancelled older run that failed does not.
state_of() {
  # shellcheck disable=SC2016 # jq variables, not shell
  gh api "repos/{owner}/{repo}/commits/$1/check-runs?per_page=100" --jq '
    [.check_runs[] | {n: .name, s: (.conclusion // ""), st: .status, t: (.started_at // "")}]
    | group_by(.n) | map(max_by(.t)) as $c
    | ($c | map(select(.s == "failure" or .s == "timed_out" or .s == "startup_failure") | .n)) as $f
    | ($c | map(select(.st != "completed") | .n)) as $p
    | if ($f | length) > 0 then "failed " + ($f | join(", "))
      elif ($p | length) > 0 then "pending " + ($p | join(", ")) else "green" end' 2>/dev/null
}
# "conflict" when the PR cannot merge into its base (GitHub: mergeable_state dirty), then failed checks,
# then "unanswered" review threads (resolved or not, review-replies.sh), else its check state.
pr_state() {
  [ "$(gh api "repos/{owner}/{repo}/pulls/$1" --jq .mergeable_state 2>/dev/null)" = dirty ] && { echo "conflict with the base branch"; return; }
  st="$(state_of "$2")"
  case "$st" in failed*) echo "$st"; return ;; esac
  n="$(sh "$here/review-replies.sh" "$1" 2>/dev/null | wc -l | tr -d ' ')"
  [ "${n:-0}" -gt 0 ] && { echo "unanswered review threads: $n"; return; }
  echo "$st"
}
# "<number> <head sha> <head branch> <title...>" per open PR.
open_prs() {
  gh api "repos/{owner}/{repo}/pulls?state=open&per_page=100" \
    --jq '.[] | "\(.number) \(.head.sha) \(.head.ref) \(.title)"' 2>/dev/null
}

if [ "${1:-}" = --list ]; then
  open_prs | head -n 10 | while read -r num sha _ title; do
    case "$(pr_state "$num" "$sha")" in failed* | conflict* | unanswered*) echo "- #$num $title" ;; esac
  done | head -n 5
  exit 0
fi

# Named PRs: a reply that calls several PRs ready checks each one, on any branch.
if [ "${1:-}" = --check ] && [ $# -gt 1 ]; then
  shift; rc=0
  for n in "$@"; do
    sha="$(gh api "repos/{owner}/{repo}/pulls/$n" --jq .head.sha 2>/dev/null)"
    st="$([ -n "$sha" ] && pr_state "$n" "$sha")"
    echo "PR #$n: ${st:-unknown}"; [ "$st" = green ] || rc=1
  done
  exit "$rc"
fi

input=""; [ "${1:-}" = --check ] || input="$(cat)"
# Claude Code sets CLAUDE_PROJECT_DIR; Codex sends the session's cwd in the payload.
dir="${CLAUDE_PROJECT_DIR:-}"
[ -n "$dir" ] || dir="$(printf '%s' "$input" | tr '\n' ' ' | sed -n -E 's/.*"cwd": *"(([^"\\]|\\.)*)".*/\1/p')"
cd "${dir:-.}" 2>/dev/null || exit 0
branch="$(git symbolic-ref -q --short HEAD 2>/dev/null)" || exit 0

pr="$(open_prs | awk -v b="$branch" '$3 == b {print $1, $2; exit}')"
[ -n "$pr" ] || exit 0
sha="${pr#* }"; pr="${pr%% *}"
checks="$(pr_state "$pr" "$sha")" || exit 0
kind="${checks%% *}"; names="$(printf '%s' "${checks#* }" | sed 's/["\\]//g')"
if [ "${1:-}" = --check ]; then
  echo "PR #$pr: $checks"; [ "$kind" = green ]; exit
fi
case "$kind" in failed | pending | conflict | unanswered) ;; *) exit 0 ;; esac

# Once per state: a new push or a pending check that turns red blocks again.
memo="$(git rev-parse --git-dir 2>/dev/null)/agent-playbook-stop"
[ "$(cat "$memo" 2>/dev/null)" = "$pr $sha $checks" ] && exit 0
printf '%s\n' "$pr $sha $checks" > "$memo" 2>/dev/null || exit 0

if [ "$kind" = conflict ]; then
  reason="PR #$pr has a merge conflict with its base branch. Do not call it ready. Merge the base into the branch, resolve the conflict (regenerate generated files), run the checks and push."
elif [ "$kind" = unanswered ]; then
  reason="PR #$pr has review threads with no reply (sh .agents/scripts/review-replies.sh $pr), some maybe resolved by GitHub after a push. Do not call it ready. Reply on each with what changed and the commit, or why not (review-comments skill)."
elif [ "$kind" = failed ]; then
  reason="PR #$pr has failed checks: $names. Do not call it ready. Find the cause in the log (gh api repos/{owner}/{repo}/commits/$sha/check-runs, then gh api repos/{owner}/{repo}/actions/jobs/<id>/logs), fix it and push. If your change did not cause it or it needs the user, say so in your reply."
else
  reason="PR #$pr has checks still running: $names. Do not call it ready yet. Wait for them, then fix what fails; if you must answer first, say which checks still run."
fi
printf '{"decision":"block","reason":"%s"}\n' "$reason"
exit 0
