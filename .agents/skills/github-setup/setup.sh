#!/bin/sh
# Apply the playbook's GitHub repository standard (ADR 0018). Safe to run again.
#
#   ./agent github-setup [--repo owner/name] [--checks "a,b"] [--approvals N] [--dry-run] [--yes]
#
# Runs in the sandbox or dev container (gh is included). Reuses a GitHub login if there is one, else logs in
# once; the login stays in the login volume. In a terminal it needs no options: it shows the plan, lets you
# change the checks or approvals, and saves to GitHub only after you choose "Save". Without a terminal: --yes saves.
set -eu
# shellcheck source=SCRIPTDIR/../../scripts/ask.sh
. "$(dirname "$0")/../../scripts/ask.sh"

REPO=""; CHECKS=""; APPROVALS=0; DRY=0; YES=0
while [ $# -gt 0 ]; do
  case "$1" in
    --repo) REPO="$2"; shift 2 ;;
    --checks) CHECKS="$2"; shift 2 ;;
    --approvals) APPROVALS="$2"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --yes|-y) YES=1; shift ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done
[ -z "${AGENT_YES:-}" ] || YES=1

command -v gh >/dev/null 2>&1 || { echo "gh is required. Run this with ./agent github-setup (gh is in the sandbox)." >&2; exit 1; }

# GitHub login, first that works: GH_TOKEN, an existing gh login, the git credential helper (VS Code forwards
# the host's into the dev container), then a device login once. gh keeps that login in ~/.config/gh, which the
# login volume keeps, so later runs ask nothing.
if [ -z "${GH_TOKEN:-}" ] && ! gh api user >/dev/null 2>&1; then
  token="$(printf 'protocol=https\nhost=github.com\n\n' | GIT_TERMINAL_PROMPT=0 git credential fill 2>/dev/null \
    | sed -n 's/^password=//p' || true)"
  if [ -n "$token" ] && GH_TOKEN="$token" gh api user >/dev/null 2>&1; then
    GH_TOKEN="$token"; export GH_TOKEN
  else
    [ -t 0 ] || { echo "Not logged in to GitHub. Set GH_TOKEN or run interactively." >&2; exit 1; }
    echo "Log in to GitHub once: open https://github.com/login/device on any device and enter the code below."
    # stdin from /dev/null: no browser, prompt or "Press Enter". Drop gh's notes about clipboard and tips.
    gh auth login --hostname github.com --git-protocol https --web --scopes repo,workflow </dev/null 2>&1 \
      | grep --line-buffered -v -E 'clipboard|xsel|Termux|Did you know|expiring|Open this URL|plain text' || true
    gh api user >/dev/null 2>&1 || { echo "GitHub login failed. Run this again." >&2; exit 1; }
    gh auth setup-git --hostname github.com >/dev/null 2>&1 || true
  fi
fi

if [ -z "$REPO" ]; then
  url="$(git remote get-url origin 2>/dev/null || true)"
  REPO="$(printf '%s' "$url" | sed -E 's#^(https://|git@)github\.com[:/]##; s#\.git$##')"
  case "$REPO" in */*) ;; *) ask_text "GitHub repo (owner/name)" ""; REPO="$ASK_TEXT" ;; esac
  case "$REPO" in */*) ;; *) echo "Cannot detect the repo. Use --repo owner/name." >&2; exit 1 ;; esac
fi

DEFAULT_BRANCH="$(gh api "repos/$REPO" --jq .default_branch)"

# Required checks: every CI job that ran on the last 5 pull requests, whatever the language or build tool
# (GitHub check runs, not build files). Bot PRs often run none, so one PR is not enough.
# CodeQL default setup (Analyze jobs) reports to the Security tab and is not a gate.
if [ -z "$CHECKS" ]; then
  # The Dependabot auto-merge job is a helper, not a gate: it runs only on Dependabot PRs.
  gates='.check_runs[] | select(.app.slug == "github-actions" and (.name | startswith("Analyze (") | not)
    and .name != "automerge") | .name'
  CHECKS="$(for sha in $(gh api "repos/$REPO/pulls?state=all&per_page=5" --jq '.[].head.sha'); do
    gh api "repos/$REPO/commits/$sha/check-runs" --jq "$gates"; done | sort -u | paste -sd, -)"
  # PR order (ADR 0023): the dependencies check is always required when its workflow exists.
  if [ -f .github/workflows/pr-dependencies.yml ]; then
    case ",$CHECKS," in *,dependencies,*) ;; *) CHECKS="${CHECKS:+$CHECKS,}dependencies" ;; esac
  fi
  # PR text (ADR 0049): always required when its workflow exists.
  if [ -f .github/workflows/pr-text.yml ]; then
    case ",$CHECKS," in *,pr-text,*) ;; *) CHECKS="${CHECKS:+$CHECKS,}pr-text" ;; esac
  fi
  # Secret scan (ADR 0034): always required when its workflow exists.
  if [ -f .github/workflows/secret-scan.yml ]; then
    case ",$CHECKS," in *,secrets,*) ;; *) CHECKS="${CHECKS:+$CHECKS,}secrets" ;; esac
  fi
fi

build_ruleset() {
  checks_json=""
  old_ifs="$IFS"; IFS=','
  for c in $CHECKS; do
    [ -n "$c" ] && checks_json="$checks_json${checks_json:+,}{\"context\":\"$c\"}"
  done
  IFS="$old_ifs"

  RULESET_NAME="agent-playbook: default branch"
  rules="{\"type\":\"deletion\"},{\"type\":\"non_fast_forward\"},{\"type\":\"required_linear_history\"},"
  rules="$rules{\"type\":\"pull_request\",\"parameters\":{\"required_approving_review_count\":$APPROVALS,\"dismiss_stale_reviews_on_push\":true,\"require_code_owner_review\":false,\"require_last_push_approval\":false,\"required_review_thread_resolution\":true,\"allowed_merge_methods\":[\"squash\"]}}"
  [ -n "$checks_json" ] && rules="$rules,{\"type\":\"required_status_checks\",\"parameters\":{\"strict_required_status_checks_policy\":false,\"required_status_checks\":[$checks_json]}}"
  ruleset="{\"name\":\"$RULESET_NAME\",\"target\":\"branch\",\"enforcement\":\"active\",\
  \"conditions\":{\"ref_name\":{\"include\":[\"~DEFAULT_BRANCH\"],\"exclude\":[]}},\
  \"bypass_actors\":[{\"actor_id\":5,\"actor_type\":\"RepositoryRole\",\"bypass_mode\":\"pull_request\"}],\
  \"rules\":[$rules]}"
}

say() { printf '%s\n' "$*"; }
plan() {
  say "Settings for GitHub (nothing is saved yet):"
  say "Repo:            $REPO (default branch: $DEFAULT_BRANCH)"
  say "Merge:           squash only, title = PR title, body = PR body, delete branch, auto-merge on"
  say "Actions:         read-only token by default, may open and approve PRs (release-please, self-update)"
  say "Ruleset:         no force-push or deletion, linear history, PR required ($APPROVALS approvals), threads resolved"
  say "Required checks: ${CHECKS:-none found (run again after the first PR with CI)}"
  say "Bypass:          repository admins, through a PR only (lets you merge bot PRs whose checks did not run)"
  say "Security:        Dependabot alerts and security updates, secret scanning with push protection, CodeQL"
}
plan
[ "$DRY" -eq 1 ] && { say "Dry run: nothing changed."; exit 0; }
if [ "$YES" -eq 0 ]; then
  ask_tty || { say "Not a terminal. Re-run with --yes to apply."; exit 1; }
  while :; do
    ask_pick "Save these settings to $REPO on GitHub?" 1 "Save: write all settings above to GitHub now" \
      "Edit the required checks first (nothing saved yet)" \
      "Edit the approvals a PR needs first (now $APPROVALS, nothing saved yet)" "Cancel: save nothing, change nothing"
    case "$ASK_PICK" in
      1) break ;;
      2) ask_text "Required checks, comma-separated (empty = none)" "$CHECKS"; CHECKS="$(printf '%s' "$ASK_TEXT" | tr -d ' ')" ;;
      3) ask_text "Approvals a PR needs" "$APPROVALS"
         case "$ASK_TEXT" in ''|*[!0-9]*) say "Not a number, kept $APPROVALS." ;; *) APPROVALS="$ASK_TEXT" ;; esac ;;
      *) say "Nothing changed."; exit 0 ;;
    esac
    say "---"; plan
  done
fi
build_ruleset

gh api -X PATCH "repos/$REPO" \
  -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=false \
  -f squash_merge_commit_title=PR_TITLE -f squash_merge_commit_message=PR_BODY \
  -F delete_branch_on_merge=true -F allow_auto_merge=true -F allow_update_branch=false >/dev/null

gh api -X PUT "repos/$REPO/actions/permissions/workflow" \
  -f default_workflow_permissions=read -F can_approve_pull_request_reviews=true >/dev/null

id="$(gh api "repos/$REPO/rulesets" --jq ".[] | select(.name==\"$RULESET_NAME\") | .id" | head -n 1)"
if [ -n "$id" ]; then
  printf '%s' "$ruleset" | gh api -X PUT "repos/$REPO/rulesets/$id" --input - >/dev/null
else
  printf '%s' "$ruleset" | gh api -X POST "repos/$REPO/rulesets" --input - >/dev/null
fi

# Security (ADR 0036). Free on public repos. Private repos may need GitHub Advanced Security: skip, do not fail.
on=""; off=""
turn_on() { label="$1"; shift; if "$@" >/dev/null 2>&1; then on="$on${on:+, }$label"; else off="$off${off:+, }$label"; fi; }
turn_on "Dependabot alerts" gh api -X PUT "repos/$REPO/vulnerability-alerts"
turn_on "Dependabot security updates" gh api -X PUT "repos/$REPO/automated-security-fixes"
turn_on "secret scanning with push protection" gh api -X PATCH "repos/$REPO" \
  -f "security_and_analysis[secret_scanning][status]=enabled" \
  -f "security_and_analysis[secret_scanning_push_protection][status]=enabled"
turn_on "CodeQL" gh api -X PATCH "repos/$REPO/code-scanning/default-setup" -f state=configured

say "---"
say "Result:    $REPO follows the playbook GitHub standard."
say "Security:  on: ${on:-none}${off:+. Not available for this repo: $off}"
# A person at the terminal needs no advice; an agent reading the output learns how to open PRs here.
if ask_tty; then say "Next:      nothing for you. GitHub now applies these rules to every PR."
else say "Next:      open PRs with a Conventional Commit title; they merge by squash."; fi
