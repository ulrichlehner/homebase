#!/bin/sh
# Playbook migrations (ADR 0030). Each file in .agents/migrations/ brings project content to a new standard.
#
#   sh .agents/skills/migrate/migrate.sh              list pending migrations, oldest first
#   sh .agents/skills/migrate/migrate.sh --done ID    record ID as the last applied migration
#   sh .agents/skills/migrate/migrate.sh --applied ID exit 0 if ID is applied
#   sh .agents/skills/migrate/migrate.sh --check      run the check of every applied migration
#   sh .agents/skills/migrate/migrate.sh --breaking   list pending breaking migrations: "<file> <impact>"
set -eu
lock=.agents/playbook.lock
dir=.agents/migrations
num() { n="$(printf '%s' "$1" | sed 's/^0*//')"; echo "${n:-0}"; }
last="$(num "$(awk '$1=="migrated" {print $2}' "$lock" 2>/dev/null || true)")"
field() { sed -n "2,8s/^$1: //p" "$2" | head -n 1; }
# A migration with "guide: <name>" changes an optional guide (ADR 0047): it applies only where that guide is adopted.
skip() { g="$(field guide "$1")"; [ -n "$g" ] && ! sh .agents/scripts/guides.sh --adopted "$g" 2>/dev/null; }

case "${1:-}" in
  --done)
    id="${2:?usage: migrate.sh --done ID}"
    [ -f "$lock" ] || { echo "No $lock. Install the playbook first." >&2; exit 1; }
    # The line goes right after "harness" (where the installer keeps it).
    awk -v id="$id" '$1=="migrated" {next} {print} $1=="harness" {print "migrated " id; p=1} END {if (!p) print "migrated " id}' \
      "$lock" > "$lock.tmp" && mv "$lock.tmp" "$lock" ;;
  --applied)
    [ "$(num "${2:?usage: migrate.sh --applied ID}")" -le "$last" ] ;;
  --check)
    fail=0
    for f in "$dir"/[0-9][0-9][0-9][0-9]-*.md; do
      [ -f "$f" ] || continue
      [ "$(num "$(basename "$f" | cut -c1-4)")" -le "$last" ] || continue
      skip "$f" && continue
      cmd="$(field check "$f")"; [ -n "$cmd" ] || continue
      echo "migration $(basename "$f" .md): $cmd"
      sh -c "$cmd" || fail=1
    done
    exit "$fail" ;;
  --breaking)
    for f in "$dir"/[0-9][0-9][0-9][0-9]-*.md; do
      [ -f "$f" ] || continue
      [ "$(num "$(basename "$f" | cut -c1-4)")" -gt "$last" ] || continue
      skip "$f" && continue
      impact="$(field breaking "$f")"; [ -n "$impact" ] && printf '%s %s\n' "$f" "$impact"
    done
    exit 0 ;;
  "")
    for f in "$dir"/[0-9][0-9][0-9][0-9]-*.md; do
      [ -f "$f" ] || continue
      [ "$(num "$(basename "$f" | cut -c1-4)")" -gt "$last" ] || continue
      skip "$f" || echo "$f"
    done
    exit 0 ;;
  *) sed -n '3,8p' "$0"; exit 2 ;;
esac
