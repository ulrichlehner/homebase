#!/bin/sh
# Review threads of a PR that nobody answered (review-comments skill, ADR 0060): one line per thread whose
# comments are all by its first commenter, resolved or not. GitHub resolves outdated threads and fixed
# code-scanning alerts by itself, so "resolved" does not mean "answered". REST only (no GraphQL).
#
#   review-replies.sh [<pr-number>]   default: the open PR of the current branch
#
# Exit 0: every thread has a reply. Exit 1: some do not (listed). Exit 2: no PR or gh failed.
# Used by before-stop.sh and the review-replies workflow (a required check).
set -eu

pr="${1:-}"
if [ -z "$pr" ]; then
  branch="$(git symbolic-ref -q --short HEAD)" || exit 2
  pr="$(gh api "repos/{owner}/{repo}/pulls?state=open&per_page=100" \
    --jq ".[] | select(.head.ref == \"$branch\") | .number" | head -n 1)"
fi
[ -n "$pr" ] || { echo "review-replies: no open PR for this branch" >&2; exit 2; }

# A reply points at the thread's first comment (in_reply_to_id). Answered: a reply by someone else.
# shellcheck disable=SC2016 # jq variables, not shell
out="$(gh api "repos/{owner}/{repo}/pulls/$pr/comments?per_page=100" --jq '
  . as $all | .[] | select(.in_reply_to_id == null) | . as $root
  | select([$all[] | select(.in_reply_to_id == $root.id and .user.login != $root.user.login)] | length == 0)
  | "\(.html_url) \(.user.login): \(.body | split("\n")[0] | .[0:100])"')" || exit 2
[ -z "$out" ] && exit 0
printf '%s\n' "$out"
exit 1
