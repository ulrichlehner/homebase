#!/bin/sh
# Fail while a PR this PR depends on is still open (ADR 0023, ADR 0056). Runs in the pr-dependencies workflow.
#
# Reads "Depends on ..." lines from the PR description: #12, owner/repo#12, owner/repo/pull/12, or a full
# GitHub URL (also inside a Markdown link). A dependency in another repo that the token cannot read (a private
# repo of another organization) is skipped with a notice: the reviewer checks it by hand. A number that does
# not exist in this repo fails, since it is most likely a typo.
#
# Needs gh and GH_TOKEN. Input: PR_BODY, else the body in $GITHUB_EVENT_PATH. Repo: GITHUB_REPOSITORY.
set -eu
repo="${GITHUB_REPOSITORY:?GITHUB_REPOSITORY is not set}"
body="${PR_BODY-}"
if [ -z "$body" ] && [ -n "${GITHUB_EVENT_PATH:-}" ]; then
  body="$(jq -r '.pull_request.body // ""' "$GITHUB_EVENT_PATH")"
fi

# One "owner/repo number" per line. The body is data: it is only matched, never run.
refs="$(printf '%s\n' "$body" | tr -d '\r' | grep -i 'depends on' \
  | grep -oE '(https?://[^/ ]+/)?[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+(/(pull|issues)/|#)[0-9]+|(^|[^A-Za-z0-9_./-])#[0-9]+' \
  | sed -E 's#^https?://[^/]+/##; s#/(pull|issues)/# #; s#^[^A-Za-z0-9#]*##; s#^\##'"$repo"' #; s/#/ /' \
  | sort -u || true)"
[ -n "$refs" ] || { echo "No dependencies."; exit 0; }

fail=0
while read -r dep num; do
  [ -n "$dep" ] || continue
  if out="$(gh api "repos/$dep/issues/$num" --jq '.state' 2>&1)"; then
    case "$out" in
      open) echo "::error::Waiting for $dep#$num: it is still open. Merge or close it; this check then runs again on its own."; fail=1 ;;
      *) echo "Done: $dep#$num ($out)" ;;
    esac
  elif [ "$dep" != "$repo" ] && printf '%s' "$out" | grep -qE 'HTTP 40[34]'; then
    echo "::notice::Skipped $dep#$num: this check cannot read that repo. Check by hand that it is merged before you merge."
  else
    echo "::error::$dep#$num: $out"; fail=1
  fi
done <<REFS
$refs
REFS
exit "$fail"
