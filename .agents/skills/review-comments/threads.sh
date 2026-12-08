#!/bin/sh
# shellcheck disable=SC2016 # GraphQL variables ($owner, $id) must not expand.
# Review threads of a pull request (review-comments skill, ADR 0021, 0060).
#
#   threads.sh list [pr-number]          unresolved threads: thread id, comment id, path:line, author, first line
#   threads.sh reply <comment-id> <text> reply on the thread of that comment
#   threads.sh resolve <thread-id>       mark the thread resolved
#   threads.sh done <comment-id> <text>  reply on the thread of that comment, then resolve it (the usual step)
#
# Needs gh with a login (the sandbox has it). PR number defaults to the PR of the current branch.
set -eu

repo="$(gh repo view --json nameWithOwner --jq .nameWithOwner)"
owner="${repo%/*}"; name="${repo#*/}"

case "${1:-}" in
  list)
    pr="${2:-$(gh pr view --json number --jq .number)}"
    gh api graphql -F owner="$owner" -F name="$name" -F pr="$pr" -f query='
      query($owner:String!,$name:String!,$pr:Int!){repository(owner:$owner,name:$name){pullRequest(number:$pr){
        reviewThreads(first:100){nodes{id isResolved path line
          comments(first:1){nodes{databaseId author{login} body}}}}}}}' \
      --jq '.data.repository.pullRequest.reviewThreads.nodes[] | select(.isResolved|not)
        | "\(.id)\t\(.comments.nodes[0].databaseId)\t\(.path):\(.line // "-")\t\(.comments.nodes[0].author.login)\t\(.comments.nodes[0].body | split("\n")[0])"'
    ;;
  reply)
    [ $# -eq 3 ] || { echo "usage: threads.sh reply <comment-id> <text>" >&2; exit 2; }
    pr="$(gh pr view --json number --jq .number)"
    gh api "repos/$repo/pulls/$pr/comments/$2/replies" -f body="$3" --jq .html_url
    ;;
  resolve)
    [ $# -eq 2 ] || { echo "usage: threads.sh resolve <thread-id>" >&2; exit 2; }
    gh api graphql -f id="$2" -f query='mutation($id:ID!){resolveReviewThread(input:{threadId:$id}){thread{isResolved}}}' \
      --jq '.data.resolveReviewThread.thread.isResolved'
    ;;
  done)
    [ $# -eq 3 ] || { echo "usage: threads.sh done <comment-id> <text>" >&2; exit 2; }
    pr="$(gh pr view --json number --jq .number)"
    thread="$(gh api graphql -F owner="$owner" -F name="$name" -F pr="$pr" -f query='
      query($owner:String!,$name:String!,$pr:Int!){repository(owner:$owner,name:$name){pullRequest(number:$pr){
        reviewThreads(first:100){nodes{id comments(first:100){nodes{databaseId}}}}}}}' \
      --jq ".data.repository.pullRequest.reviewThreads.nodes[] | select(any(.comments.nodes[]; .databaseId == $2)) | .id")"
    [ -n "$thread" ] || { echo "no review thread has comment $2" >&2; exit 1; }
    gh api "repos/$repo/pulls/$pr/comments/$2/replies" -f body="$3" --jq .html_url
    "$0" resolve "$thread"
    ;;
  *) sed -n '3,10p' "$0"; exit 2 ;;
esac
