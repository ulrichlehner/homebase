#!/bin/sh
# CI hygiene (ci-speed skill, agent-playbook ADR 0045), for any language. Fails when a GitHub Actions workflow
#  - runs on pull requests but does not cancel the run of an older push (no "cancel-in-progress"), or
#  - has a job without "timeout-minutes" (a hung job then blocks a runner for 6 hours).
# Jobs that call a reusable workflow ("uses:") cannot set a timeout and are skipped.
#
#   sh .agents/skills/ci-speed/ci-lint.sh [workflow files]     default: .github/workflows/*.yml *.yaml
set -eu
[ "$#" -gt 0 ] || set -- .github/workflows/*.yml .github/workflows/*.yaml
fail=0
for f in "$@"; do
  [ -f "$f" ] || continue
  if grep -qE '^on:.*pull_request|^  pull_request(_target)?:|^  - pull_request' "$f" && ! grep -q 'cancel-in-progress:' "$f"; then
    echo "$f: runs on pull requests but has no concurrency group with cancel-in-progress"; fail=1
  fi
  awk -v f="$f" '
    function ind(s) { match(s, /^ */); return RLENGTH }
    function done_job() { if (job != "" && !ok) { printf "%s: job %s has no timeout-minutes\n", f, job; bad = 1 } job = "" }
    /^[ \t]*(#.*)?$/ { next }
    /^jobs:/ { injobs = 1; jind = -1; next }
    injobs && /^[^ ]/ { done_job(); injobs = 0 }
    !injobs { next }
    jind < 0 { jind = ind($0) }
    ind($0) == jind { done_job(); job = $0; sub(/^ */, "", job); sub(/:.*/, "", job); ok = 0; pind = -1; next }
    job != "" && pind < 0 { pind = ind($0) }
    job != "" && ind($0) == pind && $0 ~ /^ *(timeout-minutes|uses):/ { ok = 1 }
    END { done_job(); exit bad }' "$f" || fail=1
done
exit "$fail"
