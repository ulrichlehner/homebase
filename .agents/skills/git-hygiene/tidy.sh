#!/bin/sh
# Keep the local clone clean (ADR 0019). Safe: never deletes unpushed work or a dirty branch.
#
#   ./agent tidy            (or: sh .agents/skills/git-hygiene/tidy.sh)
#   tidy.sh --quiet         print only what changed (for session-start hooks)
#
# 1. Fetch and prune remote branches.
# 2. If the current branch is merged (its remote branch is gone) and the tree is clean: switch to main.
# 3. Fast-forward main to origin/main.
# 4. Delete local branches whose remote branch is gone (merged PRs; GitHub deletes them after merge),
#    but only if every local commit was pushed: the local tip must equal the remote tip seen before the prune.
# 5. List branches it kept, with the reason.
set -eu

QUIET=0; [ "${1:-}" = "--quiet" ] && QUIET=1
info() { [ "$QUIET" -eq 1 ] || echo "$*"; }   # status lines; changes always print with echo

git rev-parse --git-dir >/dev/null 2>&1 || { info "Not a git repository."; exit 0; }
git remote get-url origin >/dev/null 2>&1 || { info "No origin remote."; exit 0; }
# In the sandbox, let git use the gh login for https remotes.
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then gh auth setup-git >/dev/null 2>&1 || true; fi

main="$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#^origin/##')"
[ -n "$main" ] || main=main

# Remote tips before the prune: a gone branch is safe to drop only if its local tip was pushed.
known="$(git for-each-ref --format='%(refname:lstrip=3) %(objectname)' refs/remotes/origin)"
pushed() { [ "$(printf '%s\n' "$known" | awk -v b="$1" '$1==b {print $2}')" = "$(git rev-parse "refs/heads/$1")" ]; }

git fetch --prune --quiet origin || { info "Fetch failed; nothing changed."; exit 0; }

current="$(git symbolic-ref --quiet --short HEAD || echo "")"
clean=1; [ -z "$(git status --porcelain)" ] || clean=0
gone() { git for-each-ref --format='%(refname:short) %(upstream:track)' refs/heads | awk '$2=="[gone]" {print $1}'; }

if [ -n "$current" ] && [ "$current" != "$main" ] && gone | grep -qx "$current"; then
  if [ "$clean" -eq 1 ] && pushed "$current"; then
    git switch --quiet "$main"; current="$main"
    echo "Switched to $main (your branch was merged)."
  elif [ "$clean" -eq 0 ]; then
    info "Kept $current: merged, but you have uncommitted changes."
  else
    info "Kept $current: its remote branch is gone, but it may have commits that were never pushed."
  fi
fi

if [ "$current" = "$main" ]; then
  before="$(git rev-parse HEAD)"
  if [ "$clean" -eq 1 ] && git merge --ff-only --quiet "origin/$main" 2>/dev/null; then
    [ "$before" = "$(git rev-parse HEAD)" ] && info "$main is at origin/$main." || echo "$main updated to origin/$main."
  else info "Kept $main: local commits or changes that are not on origin/$main."; fi
else
  before="$(git rev-parse "refs/heads/$main" 2>/dev/null || true)"
  if git fetch --quiet origin "$main:$main" 2>/dev/null && [ "$before" != "$(git rev-parse "refs/heads/$main")" ]; then
    echo "$main updated to origin/$main (you stay on $current)."
  fi
fi

deleted=""
for b in $(gone); do
  [ "$b" = "$current" ] && continue
  if pushed "$b"; then git branch -D --quiet "$b" && deleted="$deleted $b"
  else info "Kept $b: remote branch is gone, but it may have commits that were never pushed. Delete it with: git branch -D $b"; fi
done
[ -n "$deleted" ] && echo "Deleted merged branches:$deleted"
[ "$QUIET" -eq 1 ] && exit 0

git for-each-ref --format='%(refname:short) %(upstream) %(upstream:track)' refs/heads | while read -r b up track; do
  [ "$b" = "$main" ] && continue
  if [ -z "$up" ]; then echo "Kept $b: never pushed."
  elif [ "$b" != "$current" ] && [ "$track" != "[gone]" ]; then echo "Kept $b: open (remote branch exists)."; fi
done
echo "Now on: $(git symbolic-ref --quiet --short HEAD || git rev-parse --short HEAD)"
