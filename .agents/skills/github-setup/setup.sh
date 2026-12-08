#!/bin/sh
# Apply the playbook's GitHub repository standard (ADR 0018). Safe to run again.
#
#   ./agent github-setup [--repo owner/name] [--checks "a,b"] [--approvals N] [--dry-run] [--yes]
#   ./agent github-setup --check     read-only: one line per setting that differs from the standard
#   ./agent github-setup --dismiss   do not ask again until something new differs (kept in playbook.lock)
#
# Runs in the sandbox or dev container (gh is included). Reuses a GitHub login if there is one, else logs in
# once; the login stays in the login volume. In a terminal it needs no options: it shows the plan, lets you
# change the checks or approvals, and saves to GitHub only after you choose "Save". Without a terminal: --yes saves.
set -eu
# shellcheck source=SCRIPTDIR/../../scripts/ask.sh
. "$(dirname "$0")/../../scripts/ask.sh"

REPO=""; CHECKS=""; APPROVALS=0; DRY=0; YES=0; CHECK=0; DISMISS=0
while [ $# -gt 0 ]; do
  case "$1" in
    --repo) REPO="$2"; shift 2 ;;
    --checks) CHECKS="$2"; shift 2 ;;
    --approvals) APPROVALS="$2"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --yes|-y) YES=1; shift ;;
    --check) CHECK=1; shift ;;
    --dismiss) DISMISS=1; shift ;;
    -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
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
    [ "$CHECK" -eq 0 ] || exit 2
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
  case "$REPO" in */*) ;; *) [ "$CHECK" -eq 0 ] || exit 2; ask_text "GitHub repo (owner/name)" ""; REPO="$ASK_TEXT" ;; esac
  case "$REPO" in */*) ;; *) echo "Cannot detect the repo. Use --repo owner/name." >&2; exit 1 ;; esac
fi

DEFAULT_BRANCH="$(gh api "repos/$REPO" --jq .default_branch)"

# Rulesets (and branch protection) on a private repo need GitHub Pro, Team or Enterprise; GitHub answers 403.
# Then skip the ruleset, say why, and apply the rest.
RULESETS=1
gh api "repos/$REPO/rulesets" >/dev/null 2>&1 || RULESETS=0

# Required checks: every CI job that ran on the last 5 pull requests, whatever the language or build tool
# (GitHub check runs, not build files). Bot PRs often run none, so one PR is not enough.
# CodeQL default setup (Analyze jobs) reports to the Security tab and is not a gate.
if [ -z "$CHECKS" ]; then
  # Helpers, not gates: the Dependabot auto-merge job runs only on Dependabot PRs, the conflicts job only after pushes.
  gates='.check_runs[] | select(.app.slug == "github-actions" and (.name | startswith("Analyze (") | not)
    and .name != "automerge" and .name != "conflicts") | .name'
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
  # Review replies (ADR 0060): always required when its workflow exists.
  if [ -f .github/workflows/review-replies.yml ]; then
    case ",$CHECKS," in *,review-replies,*) ;; *) CHECKS="${CHECKS:+$CHECKS,}review-replies" ;; esac
  fi
  # Secret scan (ADR 0034): always required when its workflow exists.
  if [ -f .github/workflows/secret-scan.yml ]; then
    case ",$CHECKS," in *,secrets,*) ;; *) CHECKS="${CHECKS:+$CHECKS,}secrets" ;; esac
  fi
fi

say() { printf '%s\n' "$*"; }
# Differences between the live repo and this plan, one line each (--check, session start). The standard is a
# floor: extra rules or checks are fine. A setting this login cannot read is skipped, never reported.
drift() {
  r="$(gh api "repos/$REPO" --jq '[.allow_squash_merge, .allow_merge_commit, .allow_rebase_merge,
    .squash_merge_commit_title, .squash_merge_commit_message, .delete_branch_on_merge, .allow_auto_merge,
    .private, (.security_and_analysis.secret_scanning.status // ""),
    (.security_and_analysis.secret_scanning_push_protection.status // "")] | map(tostring) | join(" ")' 2>/dev/null || true)"
  # shellcheck disable=SC2086 # split the fields on purpose
  set -- $r
  if [ "$#" -ge 8 ] && [ "$1" != null ]; then
    [ "$1 $2 $3" = "true false false" ] || say "Merge: not squash-only"
    [ "$4 $5" = "PR_TITLE PR_BODY" ] || say "Merge: squash commit is not the PR title and body"
    [ "$6" = true ] || say "Merge: branches are not deleted after merge"
    [ "$RULESETS" -eq 0 ] || [ "$7" = true ] || say "Merge: auto-merge is off"
    # Security: only public repos are sure to have it (private ones may lack Advanced Security).
    if [ "$8" = false ] && [ "$#" -ge 10 ]; then
      [ "$9 ${10}" = "enabled enabled" ] || say "Security: secret scanning or push protection is off"
      gh api "repos/$REPO/automated-security-fixes" --jq .enabled 2>/dev/null | grep -qx true \
        || say "Security: Dependabot alerts or security updates are off"
      cq="$(gh api "repos/$REPO/code-scanning/default-setup" --jq .state 2>/dev/null || true)"
      [ -z "$cq" ] || [ "$cq" = configured ] || say "Security: CodeQL is off"
    fi
  fi
  a="$(gh api "repos/$REPO/actions/permissions/workflow" \
    --jq '"\(.default_workflow_permissions) \(.can_approve_pull_request_reviews)"' 2>/dev/null || true)"
  [ -z "$a" ] || [ "$a" = "read true" ] || say "Actions: token is not read-only by default, or cannot open PRs"
  [ "$RULESETS" -eq 1 ] || return 0
  # Effective rules of the default branch, from any ruleset.
  rules="$(gh api "repos/$REPO/rules/branches/$DEFAULT_BRANCH" --jq '.[] | .type,
    (select(.type=="pull_request" and .parameters.required_review_thread_resolution) | "threads"),
    (select(.type=="required_status_checks") | .parameters.required_status_checks[].context | "check:\(.)")' \
    2>/dev/null)" || return 0
  for t in pull_request deletion non_fast_forward required_linear_history threads; do
    printf '%s\n' "$rules" | grep -qx "$t" || { say "Ruleset: missing or incomplete on $DEFAULT_BRANCH"; break; }
  done
  m=""; old_ifs="$IFS"; IFS=','
  for c in $CHECKS; do printf '%s\n' "$rules" | grep -qxF "check:$c" || m="$m${m:+, }$c"; done
  IFS="$old_ifs"
  [ -z "$m" ] || say "Required checks: not required yet: $m"
}

LOCK=.agents/playbook.lock
CACHE="$(git rev-parse --git-dir 2>/dev/null || echo .git)/agent-playbook-github"
dismiss() {
  d="$(drift)"
  [ -n "$d" ] || { say "Nothing differs from the standard: nothing to dismiss."; return 0; }
  [ -f "$LOCK" ] || { say "No $LOCK. Install the playbook first." >&2; return 1; }
  h="$(printf '%s\n' "$d" | { sha256sum 2>/dev/null || shasum -a 256; } | cut -d' ' -f1)"
  { awk '$1=="version" || $1=="harness" || $1=="migrated" || $1=="guide"' "$LOCK"
    printf 'github-setup dismissed %s\n' "$h"
    awk '$1!="version" && $1!="harness" && $1!="migrated" && $1!="guide" && $1!="github-setup"' "$LOCK"
  } > "$LOCK.tmp" && mv "$LOCK.tmp" "$LOCK"
  rm -f "$CACHE"
  say "Not asked again until something new differs. Commit $LOCK so it holds for everyone."
}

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

plan() {
  say "Settings for GitHub (nothing is saved yet):"
  say "Repo:            $REPO (default branch: $DEFAULT_BRANCH)"
  if [ "$RULESETS" -eq 1 ]; then
    say "Merge:           squash only, title = PR title, body = PR body, delete branch, auto-merge on"
  else
    say "Merge:           squash only, title = PR title, body = PR body, delete branch"
    say "                 auto-merge: asked for, but GitHub keeps it off without a ruleset or branch protection"
  fi
  say "Actions:         read-only token by default, may open and approve PRs (release-please, self-update)"
  if [ "$RULESETS" -eq 1 ]; then
    say "Ruleset:         no force-push or deletion, linear history, PR required ($APPROVALS approvals), threads resolved"
    say "Required checks: ${CHECKS:-none found (run again after the first PR with CI)}"
    say "Bypass:          repository admins, through a PR only (lets you merge bot PRs whose checks did not run)"
  else
    say "Ruleset:         skipped: GitHub offers rulesets on private repos only with Pro, Team or Enterprise."
    say "                 CI still runs on every PR, but GitHub does not block a merge on red checks or open threads."
  fi
  say "Security:        Dependabot alerts and security updates, secret scanning with push protection, CodeQL"
}
[ "$CHECK" -eq 0 ] || { drift; exit 0; }
[ "$DISMISS" -eq 0 ] || { dismiss; exit $?; }
plan
[ "$DRY" -eq 1 ] && { say "Dry run: nothing changed."; exit 0; }
NOASK="Don't ask again: save nothing; the agent stops reminding until something new differs"
if [ "$YES" -eq 0 ]; then
  ask_tty || { say "Not a terminal. Re-run with --yes to apply."; exit 1; }
  while :; do
    if [ "$RULESETS" -eq 0 ]; then
      ask_pick "Save these settings to $REPO on GitHub?" 1 "Save: write all settings above to GitHub now" \
        "Cancel: save nothing, change nothing" "$NOASK"
      [ "$ASK_PICK" = 1 ] && break
      [ "$ASK_PICK" = 3 ] && { dismiss; exit $?; }
      say "Nothing changed."; exit 0
    fi
    ask_pick "Save these settings to $REPO on GitHub?" 1 "Save: write all settings above to GitHub now" \
      "Edit the required checks first (nothing saved yet)" \
      "Edit the approvals a PR needs first (now $APPROVALS, nothing saved yet)" "Cancel: save nothing, change nothing" \
      "$NOASK"
    case "$ASK_PICK" in
      1) break ;;
      5) dismiss; exit $? ;;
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

if [ "$RULESETS" -eq 1 ]; then
  id="$(gh api "repos/$REPO/rulesets" --jq ".[] | select(.name==\"$RULESET_NAME\") | .id" | head -n 1)"
  if [ -n "$id" ]; then
    printf '%s' "$ruleset" | gh api -X PUT "repos/$REPO/rulesets/$id" --input - >/dev/null
  else
    printf '%s' "$ruleset" | gh api -X POST "repos/$REPO/rulesets" --input - >/dev/null
  fi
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

rm -f "$CACHE"

# GitHub may ignore allow_auto_merge (private repo on Free): report what it kept, not what was asked.
automerge="$(gh api "repos/$REPO" --jq .allow_auto_merge 2>/dev/null || echo unknown)"

say "---"
if [ "$RULESETS" -eq 1 ]; then say "Result:    $REPO follows the playbook GitHub standard."
else say "Result:    $REPO follows the playbook GitHub standard, without the ruleset (needs GitHub Pro, Team or Enterprise)."; fi
[ "$automerge" = true ] || say "Auto-merge: not available on this plan: GitHub needs a ruleset or branch protection for it."
say "Security:  on: ${on:-none}${off:+. Not available for this repo: $off}"
# A person at the terminal needs no advice; an agent reading the output learns how to open PRs here.
if ask_tty; then say "Next:      nothing for you. GitHub now applies these rules to every PR."
else say "Next:      open PRs with a Conventional Commit title; they merge by squash."; fi
