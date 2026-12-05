#!/bin/sh
# Session start (AGENTS.md rule 12): tidy git, then tell the agent once what the user should know or do:
# a new playbook version and what it brings, an update PR to merge, upgrade work, open "Needs you" items,
# optional guides to choose or set up, pending migrations. Offers repeat every session until the user decides.
# Claude Code runs it as a SessionStart hook; its output reaches the agent. Other harnesses run it by rule.
# Prints nothing when there is nothing to do.
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || true
sh .agents/skills/git-hygiene/tidy.sh --quiet 2>/dev/null || true

gitdir="$(git rev-parse --git-dir 2>/dev/null || echo .git)"
lockfile=.agents/playbook.lock

# First session after an update: say it once.
now="$(awk '$1=="version" {print $2}' "$lockfile" 2>/dev/null || true)"
seen="$(sed -n 1p "$gitdir/agent-playbook-seen" 2>/dev/null || true)"
if [ -n "$now" ] && [ "$now" != "$seen" ]; then
  if [ -n "$seen" ]; then
    echo "Playbook: now on $now (was $seen). Tell the user once, in one line, what it brings, with the release notes link:"
    echo "https://github.com/ulrichlehner/agent-playbook/releases/tag/v$now"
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
    echo "The default branch ($base) is red: the latest run of these workflows failed. Before other work, find the cause"
    echo "in the log, fix it in its own PR (verify skill), and tell the user in one line:"
    printf '%s\n' "$red"
  fi

  # Bot PRs that wait for the user: the playbook update and release PRs. GitHub holds their checks until someone
  # with write access approves them; a push by the agent starts them too.
  update="$(gh pr list --state open --head agent-playbook/update --json url --jq '.[0].url // empty' 2>/dev/null || true)"
  # Only the bot's own commit: nobody finished it yet.
  if [ -n "$update" ] && gh pr view "$update" --json body --jq .body 2>/dev/null | grep -q '^Workflows:' \
    && [ "$(gh pr view "$update" --json commits --jq '.commits | length' 2>/dev/null)" = 1 ]; then
    echo "The playbook update PR cannot change workflow files on its own: $update"
    echo "Finish it: check out its branch, run ./agent update, commit (chore(deps): ...) and push. The push also starts its checks."
  fi
  prs="$(gh pr list --state open --author app/github-actions --json title,url --jq '.[] | "- \(.title): \(.url)"' 2>/dev/null | head -n 5 || true)"
  if [ -n "$prs" ]; then
    echo "PRs that wait for the user to merge. Remind the user once, one line each. If a PR's checks wait for approval,"
    echo "say: open the PR and click \"Approve workflows to run\":"
    printf '%s\n' "$prs"
  fi
  deps="$(gh pr list --state open --author app/dependabot --json title,url --jq '.[] | "- \(.title): \(.url)"' 2>/dev/null | head -n 5 || true)"
  if [ -n "$deps" ]; then
    echo "Open Dependabot PRs. A major update or a failed check needs upgrade work: do it yourself (maintain skill), then the user merges. Skip PRs whose checks still run:"
    printf '%s\n' "$deps"
  fi
fi

# Maintenance that is due: security alerts, end of life, slow CI (once a day).
due="$(sh .agents/skills/maintain/due.sh --daily 2>/dev/null || true)"
if [ -n "$due" ]; then
  echo "Maintenance due (maintain skill; slow CI: ci-speed skill). In your first answer, offer \"Fix now (recommended)\" and \"Later\", security first:"
  printf '%s\n' "$due"
fi

# A stale STATUS.md: many merges since it last changed, so its items may be done already.
since="$(git log -1 --format=%H -- .agents/STATUS.md 2>/dev/null || true)"
behind="$([ -z "$since" ] || git rev-list --count "$since..HEAD" 2>/dev/null || echo 0)"
if [ "${behind:-0}" -ge 5 ]; then
  echo ".agents/STATUS.md is stale: $behind commits since it last changed. Refresh it (status skill) and commit it with your next change."
fi

# Open "Needs you" items in STATUS.md: remind the user once per session.
needs="$(sed -n '/^## Needs you/,/^## /p' .agents/STATUS.md 2>/dev/null | grep '^- ' | grep -v '(nothing)' || true)"
if [ -n "$needs" ]; then
  echo "Needs you (from .agents/STATUS.md). Check each first: remove items that are done (a merged PR, a setting"
  echo "already in place). Remind the user of the rest once, one line each:"
  printf '%s\n' "$needs"
fi

# CI checks that run on PRs but are not required: a PR could merge while they are red (once a day).
missing="$(sh .agents/scripts/required-checks.sh --daily 2>/dev/null | paste -sd, - || true)"
[ -n "$missing" ] && echo "CI checks not required, so a PR can merge while they fail: $missing. Tell the user once: run ./agent github-setup (it asks before it changes anything)."

# A newer playbook: shown every session until updated, with what it brings (GitHub is asked at most once a day).
ver="$(sh .agents/scripts/playbook-version.sh --outdated 2>/dev/null || true)"
news="$(sh .agents/scripts/playbook-version.sh --news 2>/dev/null || true)"
if [ -n "$news" ]; then
  echo "Playbook update available: $ver. What it brings:"
  printf '%s\n' "$news"
  echo "Tell the user in your first answer, every session until updated: the new version and up to 3 of these points,"
  echo "with clickable options \"Update now (recommended)\" and \"Later\". Update now: merge the update PR listed above if"
  echo "there is one (the user merges), else run ./agent update on a new branch and open a PR."
elif [ -n "$ver" ]; then
  echo "Playbook: $ver"
fi

# Optional guides (ADR 0047): kept when already met, then chosen but not set up yet, then not chosen yet.
kept="$(sh .agents/scripts/guides.sh --keep-met 2>/dev/null | sed 's/^- //' | paste -sd, - | sed 's/,/, /g' || true)"
if [ -n "$kept" ]; then
  echo "Guides kept because the project already meets them: $kept. Do not ask about them. Tell the user in one line;"
  echo "they can decline any later. The change is in .agents/playbook.lock: commit it with your next change."
fi
wanted="$(sh .agents/scripts/guides.sh --wanted 2>/dev/null || true)"
if [ -n "$wanted" ]; then
  echo "Guides the user chose that are not set up yet. Set them up (guides skill), in their own PR, and say so in one line:"
  printf '%s\n' "$wanted"
fi
open="$(sh .agents/scripts/guides.sh --open 2>/dev/null || true)"
if [ -n "$open" ]; then
  echo "Optional guides not chosen yet. In your first answer, offer them (guides skill): one multi-select question with"
  echo "your harness's question tool, else a numbered list. Recommend per guide from what the project has. Never skip this:"
  printf '%s\n' "$open"
fi

pending="$(sh .agents/skills/migrate/migrate.sh 2>/dev/null || true)"
[ -n "$pending" ] || exit 0
n="$(printf '%s\n' "$pending" | grep -c .)"
echo "Playbook: $n migration(s) pending after an update:"
for f in $pending; do
  impact="$(sed -n '2,8s/^breaking: //p' "$f" | head -n 1)"
  printf -- '- %s %s%s\n' "$(sed -n '2,8s/^id: //p' "$f" | head -n 1)" "$(sed -n '2,8s/^title: //p' "$f" | head -n 1)" \
    "${impact:+  [BREAKING: $impact]}"
done
echo "In your first answer, before other work, offer to apply them (migrate skill) with clickable options:"
echo "\"Apply now (recommended)\" and \"Later\". One line on what they change. Apply them in their own branch and PR."
if sh .agents/skills/migrate/migrate.sh --breaking 2>/dev/null | grep -q .; then
  echo "BREAKING migrations change what users of this project see or do. Never apply one silently or together with others."
  echo "For each: explain the impact in plain words, show a preview before applying, and offer"
  echo "\"Preview first (recommended)\", \"Apply now\", \"Later\". Apply it in its own PR; track it in Needs you until merged."
fi
