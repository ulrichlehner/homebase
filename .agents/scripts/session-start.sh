#!/bin/sh
# Session start (AGENTS.md rule 12): tidy git, then tell the agent once what the user should know or do:
# a new playbook version and what it brings, an update PR to merge, upgrade work, open "Needs you" items,
# optional guides to choose or set up, steps after an update.
# At most 3 items are for the user, most urgent first; the rest goes to STATUS.md. Optional offers (guides, a new
# version, GitHub settings) are made once; "Needs you" items are reminded once per session (ADR 0061).
# Claude Code runs it as a SessionStart hook; its output reaches the agent. Other harnesses run it by rule.
# Prints nothing when there is nothing to do.
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || true
sh .agents/skills/git-hygiene/tidy.sh --quiet 2>/dev/null || true

gitdir="$(git rev-parse --git-dir 2>/dev/null || echo .git)"
lockfile=.agents/playbook.lock

# Items for the user: the first 3 print at once, later ones are held for STATUS.md. Urgent blocks come first.
items=0; held=""; max="${SESSION_START_MAX:-3}"
item() {
  items=$((items + 1))
  if [ "$items" -le "$max" ]; then printf '%s\n' "$1"; else held="$held$1
"; fi
}

# First session in this clone: greet and guide. First session after an update: say what it brings. Once each.
now="$(awk '$1=="version" {print $2}' "$lockfile" 2>/dev/null || true)"
seen="$(sed -n 1p "$gitdir/agent-playbook-seen" 2>/dev/null || true)"
if [ -n "$now" ] && [ "$now" != "$seen" ]; then
  if [ -n "$seen" ]; then
    echo "Playbook: now on $now (was $seen). Tell the user in one line what it brings, with this link:"
    echo "https://github.com/ulrichlehner/agent-playbook/releases/tag/v$now"
    echo "Then do the steps in .agents/UPDATING.md for versions after $seen, in a PR. Ask before a BREAKING one."
  else
    echo "First session here: open with what the playbook does for the user and their next step, max 3 lines."
  fi
  printf '%s\n' "$now" > "$gitdir/agent-playbook-seen" 2>/dev/null || true
fi

# A red default branch: the latest run of a workflow failed there. It hides in merged PRs that all showed green,
# for example when a merge by a bot token started no push workflows. Fix it before other work.
if command -v gh >/dev/null 2>&1; then
  base="$(gh api 'repos/{owner}/{repo}' --jq .default_branch 2>/dev/null || true)"
  red="$([ -z "$base" ] || gh api "repos/{owner}/{repo}/actions/runs?branch=$base&per_page=50" --jq '[.workflow_runs[]
    | select(.status == "completed" and (.event == "push" or .event == "schedule" or .event == "workflow_dispatch"))]
    | group_by(.name) | map(max_by(.created_at)) | .[] | select(.conclusion == "failure")
    | "- \(.name): \(.html_url)"' 2>/dev/null || true)"
  if [ -n "$red" ]; then
    item "$(
      echo "The default branch ($base) is red. Before other work, find the cause in the log, fix it in its own PR"
      echo "(verify skill), and tell the user in one line:"
      printf '%s\n' "$red"
    )"
  fi

  # Open PRs with a failed check or a merge conflict, any author: a session that ended red, or CI that turned red later.
  redprs="$(sh .agents/scripts/before-stop.sh --list 2>/dev/null || true)"
  if [ -n "$redprs" ]; then
    item "$(
      echo "Open PRs with a failed check, a conflict or an unanswered review. Fix them first, push, tell the user in one line:"
      printf '%s\n' "$redprs"
    )"
  fi
  # Security work and other due maintenance come next (once a day).
  due="$(sh .agents/skills/maintain/due.sh --daily 2>/dev/null || true)"
  if [ -n "$due" ]; then
    item "$(
      echo "Maintenance due (maintain skill; slow CI: ci-speed skill). In your first answer, offer \"Fix now (recommended)\" and \"Later\", security first:"
      printf '%s\n' "$due"
    )"
  fi

  # Bot PRs that wait for the user: the playbook update and release PRs.
  update="$(gh pr list --state open --head agent-playbook/update --json url --jq '.[0].url // empty' 2>/dev/null || true)"
  # Only the bot's own commit: nobody finished it yet.
  if [ -n "$update" ] && gh pr view "$update" --json body --jq .body 2>/dev/null | grep -qE '^(Workflows|OpenSpec):' \
    && [ "$(gh pr view "$update" --json commits --jq '.commits | length' 2>/dev/null)" = 1 ]; then
    echo "Finish the playbook update PR (it cannot change workflows or refresh OpenSpec itself): on its branch,"
    echo "run ./agent update, commit (chore(deps): ...) and push; that also starts its checks: $update"
  fi
  # GitHub holds their checks until someone with write access approves them: approve them with the user's login.
  heldchecks="$(sh .agents/scripts/approve-bot-checks.sh 2>/dev/null || true)"
  if [ -n "$heldchecks" ]; then
    item "$(
      echo "Held checks you could not approve. Tell the user: open the PR, click \"Approve workflows to run\":"
      printf '%s\n' "$heldchecks"
    )"
  fi
  prs="$(gh pr list --state open --author app/github-actions --json title,url --jq '.[] | "- \(.title): \(.url)"' 2>/dev/null | head -n 5 || true)"
  if [ -n "$prs" ]; then
    item "$(
      echo "PRs that wait for the user to merge. Remind once, one line each:"
      printf '%s\n' "$prs"
    )"
  fi
  # The playbook's own repo: reports from projects (retro skill, ADR 0058) wait for triage.
  if [ -d kit ] && [ -f install.sh ]; then
    # gh prints the error body on a failed call, so keep the output only when the call worked.
    reports="$(gh api -X GET search/issues -f q='repo:{owner}/{repo} is:issue is:open "Reported by an agent"' \
      --jq '.items[] | "- #\(.number) \(.title)"' 2>/dev/null)" || reports=""
    reports="$(printf '%s\n' "$reports" | head -n 5)"
    [ -n "$reports" ] && { echo "Reports from projects. Plan a fix only when CONTRIBUTING.md allows it; else comment the sighting or close:"; printf '%s\n' "$reports"; }
  fi
  deps="$(gh pr list --state open --author app/dependabot --json title,url --jq '.[] | "- \(.title): \(.url)"' 2>/dev/null | head -n 5 || true)"
  if [ -n "$deps" ]; then
    echo "Open Dependabot PRs. A major update or a failed check needs upgrade work: do it (maintain skill); the user merges:"
    printf '%s\n' "$deps"
  fi
else
  echo "gh is missing: PR checks are not watched here. Check a PR's state by hand before you call it ready."
fi

# A stale STATUS.md: many merges since it last changed, so its items may be done already.
since="$(git log -1 --format=%H -- .agents/STATUS.md 2>/dev/null || true)"
behind="$([ -z "$since" ] || git rev-list --count "$since..HEAD" 2>/dev/null || echo 0)"
if [ "${behind:-0}" -ge 5 ]; then
  echo ".agents/STATUS.md is stale: $behind commits since it last changed. Refresh it (status skill) in your next change."
fi

# Open "Needs you" items in STATUS.md: remind the user once per session.
needs="$(sed -n '/^## Needs you/,/^## /p' .agents/STATUS.md 2>/dev/null | grep '^- ' | grep -v '(nothing)' || true)"
if [ -n "$needs" ]; then
  item "$(
    echo "Needs you (.agents/STATUS.md). Drop done items; remind the user of the rest once, one line each:"
    printf '%s\n' "$needs"
  )"
fi

# GitHub settings that differ from the playbook standard (github-setup --check, at most once a day). Asked once:
# an offer the user left open is in "Needs you" by then, and that reminder covers it.
cache="$gitdir/agent-playbook-github"
# Only where the project chose the github-setup guide.
if sh .agents/scripts/guides.sh --adopted github-setup 2>/dev/null && [ "$(sed -n 1p "$cache" 2>/dev/null)" != "$(date +%Y-%m-%d)" ]; then
  d="$(sh .agents/skills/github-setup/setup.sh --check 2>/dev/null)" \
    && { date +%Y-%m-%d; printf '%s\n' "$d"; } > "$cache" 2>/dev/null || true
fi
drift="$(sed '1d' "$cache" 2>/dev/null | grep . || true)"
hash="$(printf '%s\n' "$drift" | { sha256sum 2>/dev/null || shasum -a 256; } | cut -d' ' -f1)"
if [ -n "$drift" ] && ! grep -qx "github-setup dismissed $hash" "$lockfile" 2>/dev/null \
  && ! printf '%s\n' "$needs" | grep -q 'github-setup'; then
  item "$(
    echo "GitHub settings differ from the playbook standard (github-setup skill):"
    printf '%s\n' "$drift" | sed 's/^/- /'
    echo "Offer once: \"Apply now (recommended)\" or \"Don't ask again\". No answer: add it to \"Needs you\" in STATUS.md."
  )"
fi

# A newer playbook: said once per release, with what it brings (GitHub is asked at most once a day). An open update
# PR is already in the list of PRs to merge, so nothing more is said then.
ver="$(sh .agents/scripts/playbook-version.sh --outdated 2>/dev/null || true)"
news="$(sh .agents/scripts/playbook-version.sh --news 2>/dev/null | head -n 3 || true)"
if [ -n "$ver" ] && [ -z "${update:-}" ] && [ "$(cat "$gitdir/agent-playbook-news" 2>/dev/null)" != "$ver" ]; then
  item "$(
    echo "Playbook update available: $ver. What it brings:"
    [ -z "$news" ] || printf '%s\n' "$news"
    echo "Say it once: \"Update now (recommended)\" (./agent update on a branch, then a PR) or \"Later\"."
  )"
  printf '%s\n' "$ver" > "$gitdir/agent-playbook-news" 2>/dev/null || true
fi

# Optional guides (ADR 0047): kept when already met, then chosen but not set up yet, then not chosen yet.
kept="$(sh .agents/scripts/guides.sh --keep-met 2>/dev/null | sed 's/^- //' | paste -sd, - | sed 's/,/, /g' || true)"
if [ -n "$kept" ]; then
  echo "Guides kept because the project already meets them: $kept. Tell the user in one line; do not ask."
  echo "Commit .agents/playbook.lock with your next change."
fi
wanted="$(sh .agents/scripts/guides.sh --wanted 2>/dev/null || true)"
if [ -n "$wanted" ]; then
  echo "Guides the user chose that are not set up yet. Set them up (guides skill), in their own PR, and say so in one line:"
  printf '%s\n' "$wanted"
fi
# Open guides are offered once: this marks them "offered" in the lock. ./agent guides still lists them.
open="$(sh .agents/scripts/guides.sh --offer 2>/dev/null || true)"
if [ -n "$open" ]; then
  item "$(
    echo "Optional guides not chosen yet. Offer them once, in one multi-select question (guides skill):"
    printf '%s\n' "$open"
    echo "Recorded as offered: commit .agents/playbook.lock with your next change."
  )"
fi

if [ -n "$held" ]; then
  echo "More than 3 items: keep these out of your first answer. Add them to \"Needs you\" in STATUS.md, say more is there:"
  printf '%s' "$held"
fi

