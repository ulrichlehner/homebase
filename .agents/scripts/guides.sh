#!/bin/sh
# Optional guides (ADR 0047): standards a project adopts only when they fit. The list is .agents/guides.md;
# choices are "guide <name> <state>" lines in .agents/playbook.lock. States: wanted (chosen, not set up yet),
# adopted (set up, its check runs in CI), declined, offered (session start offered it once; the user did not
# decide). A guide with no line is open: session start offers it once, then records it as offered.
#
#   sh .agents/scripts/guides.sh                    every guide with its state and what it brings
#   sh .agents/scripts/guides.sh --open             guides nobody chose yet; "(already set up)" when the check passes
#   sh .agents/scripts/guides.sh --offer            like --open, and record each as offered (session start)
#   sh .agents/scripts/guides.sh --undecided        open and offered guides (./agent guides, the installer)
#   sh .agents/scripts/guides.sh --keep-met         adopt every open guide whose check already passes; print "- <name>"
#   sh .agents/scripts/guides.sh --wanted           guides the user chose that are not set up yet
#   sh .agents/scripts/guides.sh --adopted NAME     exit 0 if NAME is adopted
#   sh .agents/scripts/guides.sh --set NAME STATE   record a choice: wanted | adopted | declined | open
#   sh .agents/scripts/guides.sh --check            run the check of every adopted guide (CI)
#   sh .agents/scripts/guides.sh --pick             choose in a terminal (./agent guides)
#   sh .agents/scripts/guides.sh --link             list adopted guides as skills, and only those (installer)
#
# A guide's skill text is .agents/skills/<name>/guide.md. Only an adopted guide gets SKILL.md (a link to it),
# so agents load the descriptions of adopted guides only (ADR 0057).
set -eu
# shellcheck source=SCRIPTDIR/ask.sh
. "$(dirname "$0")/ask.sh"
lock=.agents/playbook.lock
reg=.agents/guides.md

# One line per guide: name<TAB>summary<TAB>check
entries() {
  [ -f "$reg" ] || return 0
  awk '
    function out() { if (name != "") printf "%s\t%s\t%s\n", name, sum, chk }
    /^## / { out(); name = substr($0, 4); sum = ""; chk = ""; next }
    name == "" { next }
    /^check: / { chk = substr($0, 8); next }
    NF && sum == "" { sum = $0 }
    END { out() }' "$reg"
}
state() { s="$(awk -v n="$1" '$1=="guide" && $2==n {print $3}' "$lock" 2>/dev/null | tail -n 1)"; echo "${s:-open}"; }
known() { entries | cut -f1 | grep -qx "$1"; }

set_state() {
  name="$1"; new="$2"
  known "$name" || { echo "Unknown guide: $name. Guides: $(entries | cut -f1 | paste -sd' ' -)" >&2; exit 2; }
  case "$new" in wanted|adopted|declined|offered|open) ;; *) echo "State must be wanted, adopted, declined, offered or open" >&2; exit 2 ;; esac
  [ -f "$lock" ] || { echo "No $lock. Install the playbook first." >&2; exit 1; }
  # The order matches the installer: version, harness, migrated, guide lines by name, then files.
  { awk '$1=="version" || $1=="harness" || $1=="migrated"' "$lock"
    { awk -v n="$name" '$1=="guide" && $2!=n' "$lock"; [ "$new" = open ] || printf 'guide %s %s\n' "$name" "$new"; } | sort -k2,2
    awk '$1!="version" && $1!="harness" && $1!="migrated" && $1!="guide"' "$lock"
  } > "$lock.tmp" && mv "$lock.tmp" "$lock"
  link "$name"
}

# SKILL.md, and the .claude/skills link, exist only while a guide is adopted.
link() {
  d=".agents/skills/$1"; [ -f "$d/guide.md" ] || return 0
  if [ "$(state "$1")" = adopted ]; then
    [ -e "$d/SKILL.md" ] || ln -s guide.md "$d/SKILL.md"
    if [ -d .claude/skills ] && [ ! -e ".claude/skills/$1" ]; then ln -s "../../$d" ".claude/skills/$1"; fi
  else
    if [ -L "$d/SKILL.md" ]; then rm -f "$d/SKILL.md"; fi
    if [ -L ".claude/skills/$1" ]; then rm -f ".claude/skills/$1"; fi
  fi
}

passes() { [ -n "$1" ] && sh -c "$1" >/dev/null 2>&1; }

pick() {
  ask_tty || { echo "No terminal. Ask your agent: \"which guides fit this project?\"" >&2; exit 1; }
  entries > "${TMPDIR:-/tmp}/guides.$$"
  echo "Guides: opinionated setups for this project. The core applies either way."
  chose=0; all=2
  # One answer for the usual case (ADR 0061): the same setups in every project.
  if [ "$(awk -F '\t' '{print $1}' "${TMPDIR:-/tmp}/guides.$$" | while IFS= read -r n; do case "$(state "$n")" in open|offered) echo x ;; esac; done | grep -c .)" -gt 1 ]; then
    ask_pick "Which guides?" 1 "The full set: the agent sets up every guide in a PR you merge, then CI checks them" \
      "Let me pick: one question per guide" "Core only: no guide; nobody asks again"
    all="$ASK_PICK"
  fi
  while IFS="$(printf '\t')" read -r name sum chk; do
    st="$(state "$name")"
    case "$st" in adopted|wanted) printf -- '- %s: %s (%s)\n' "$name" "$sum" "$st"; continue ;; esac
    if passes "$chk"; then set_state "$name" adopted; printf -- '- %s: %s (already set up, kept)\n' "$name" "$sum"; continue; fi
    case "$all" in
      1) set_state "$name" wanted; chose=1; printf -- '- %s: %s (chosen)\n' "$name" "$sum"; continue ;;
      3) set_state "$name" declined; continue ;;
    esac
    ask_pick "- $name: $sum" 3 "Adopt: the agent sets it up in a PR you merge, then CI checks it" \
      "Not for this project: nothing changes, nobody asks again" "Later: nothing changes now; ./agent guides lists it"
    case "$ASK_PICK" in
      1) set_state "$name" wanted; chose=1 ;;
      2) set_state "$name" declined ;;
    esac
  done < "${TMPDIR:-/tmp}/guides.$$"
  rm -f "${TMPDIR:-/tmp}/guides.$$"
  [ "$chose" -eq 1 ] && echo "Next: start your agent (./agent). It sets up the chosen guides in one PR."
  return 0
}

case "${1:-}" in
  "")
    entries | while IFS="$(printf '\t')" read -r name sum _; do
      printf -- '- %s (%s): %s\n' "$name" "$(state "$name")" "$sum"
    done ;;
  --open | --offer | --undecided)
    entries > "${TMPDIR:-/tmp}/guides.$$"
    while IFS="$(printf '\t')" read -r name sum chk; do
      case "$(state "$name")" in open) ;; offered) [ "$1" = --undecided ] || continue ;; *) continue ;; esac
      hint=""; passes "$chk" && hint=" (already set up)"
      printf -- '- %s: %s%s\n' "$name" "$sum" "$hint"
      [ "$1" != --offer ] || set_state "$name" offered
    done < "${TMPDIR:-/tmp}/guides.$$"
    rm -f "${TMPDIR:-/tmp}/guides.$$" ;;
  --wanted)
    entries | while IFS="$(printf '\t')" read -r name sum _; do
      [ "$(state "$name")" = wanted ] && printf -- '- %s: %s\n' "$name" "$sum"
    done; exit 0 ;;
  --adopted) [ "$(state "${2:?usage: guides.sh --adopted NAME}")" = adopted ] ;;
  --set) set_state "${2:?usage: guides.sh --set NAME STATE}" "${3:?usage: guides.sh --set NAME STATE}" ;;
  --check)
    fail=0
    entries > "${TMPDIR:-/tmp}/guides.$$"
    while IFS="$(printf '\t')" read -r name _ chk; do
      if [ "$(state "$name")" != adopted ] || [ -z "$chk" ]; then continue; fi
      echo "guide $name: $chk"
      sh -c "$chk" || fail=1
    done < "${TMPDIR:-/tmp}/guides.$$"
    rm -f "${TMPDIR:-/tmp}/guides.$$"
    exit "$fail" ;;
  --keep-met)
    # A project that already meets a guide keeps it: nobody is asked again for what is already there.
    entries > "${TMPDIR:-/tmp}/guides.$$"
    while IFS="$(printf '\t')" read -r name _ chk; do
      if { [ "$(state "$name")" = open ] || [ "$(state "$name")" = offered ]; } && passes "$chk"; then set_state "$name" adopted; printf -- '- %s\n' "$name"; fi
    done < "${TMPDIR:-/tmp}/guides.$$"
    rm -f "${TMPDIR:-/tmp}/guides.$$" ;;
  --pick) pick ;;
  --link) entries | cut -f1 | while IFS= read -r name; do link "$name"; done ;;
  *) sed -n '7,16p' "$0"; exit 2 ;;
esac
