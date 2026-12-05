#!/bin/sh
# Interactive prompts for every command the user runs (ADR 0048). Source it, then call:
#
#   ask_tty                          exit 0 when a person can answer (a terminal, and AGENT_YES is not set)
#   ask_yes "Question?" y|n          exit 0 for yes. Enter takes the default. No terminal: the default.
#   ask_pick "Question" N "A" "B"..  set ASK_PICK to the chosen number (1 = "A"). Arrow keys or j/k move,
#                                    Enter picks, a digit picks that option. No terminal: N.
#                                    Each option says what happens when chosen ("Save: write ... now",
#                                    "Edit ... first (nothing saved yet)"), never a bare verb like "Apply".
#   ask_text "Prompt" "default"      set ASK_TEXT to the answer. Enter or no terminal: the default.
#
# Prompts read and write /dev/tty, so they work inside $(...) and pipes, and never wait without a terminal
# (CI, agents). AGENT_YES=1 answers every prompt with its default and every ask_yes with yes.

ask_tty() { [ -z "${AGENT_YES:-}" ] && ( : </dev/tty >/dev/tty ) 2>/dev/null; }

ask_yes() {
  if ! ask_tty; then [ -n "${AGENT_YES:-}" ] || [ "$2" = y ]; return; fi
  hint="[y/N]"; [ "$2" = y ] && hint="[Y/n]"
  printf '%s %s ' "$1" "$hint" >/dev/tty
  read -r _a </dev/tty || _a=""
  case "$_a" in y|Y|yes|Yes) return 0 ;; n|N|no|No) return 1 ;; *) [ "$2" = y ] ;; esac
}

# shellcheck disable=SC2034 # ASK_TEXT is read by the caller
ask_text() {
  ASK_TEXT="$2"; ask_tty || return 0
  if [ -n "$2" ]; then printf '%s [%s]: ' "$1" "$2" >/dev/tty; else printf '%s: ' "$1" >/dev/tty; fi
  read -r _a </dev/tty || _a=""
  [ -z "$_a" ] || ASK_TEXT="$_a"
}

ask_pick() {
  _q="$1"; ASK_PICK="$2"; shift 2
  ask_tty || return 0
  printf '%s\n' "$_q" >/dev/tty
  if [ "${TERM:-dumb}" != dumb ] && _old="$(stty -g </dev/tty 2>/dev/null)"; then
    printf '  (up/down to move, Enter to choose)\n' >/dev/tty; _ask_menu "$@"; return 0
  fi
  _i=1; for _o in "$@"; do printf '  %s) %s\n' "$_i" "$_o" >/dev/tty; _i=$((_i + 1)); done
  printf 'Choose 1-%s [%s]: ' "$#" "$ASK_PICK" >/dev/tty
  read -r _a </dev/tty || _a=""
  case "$_a" in ''|*[!0-9]*) ;; *) [ "$_a" -ge 1 ] && [ "$_a" -le $# ] && ASK_PICK="$_a" ;; esac
}

# Arrow-key menu, plain POSIX: stty for raw keys, ANSI codes to redraw. Restores the terminal on Ctrl-C.
_ask_menu() {
  _esc="$(printf '\033')"
  trap 'stty "$_old" </dev/tty; printf "\033[?25h\n" >/dev/tty; exit 130' INT TERM
  stty -icanon -echo min 1 time 0 </dev/tty
  printf '\033[?25l' >/dev/tty
  _ask_draw "$@"
  while :; do
    _k="$(dd bs=1 count=1 2>/dev/null </dev/tty)"
    if [ "$_k" = "$_esc" ]; then
      _k="$(dd bs=1 count=1 2>/dev/null </dev/tty)$(dd bs=1 count=1 2>/dev/null </dev/tty)"
      case "$_k" in '[A'|OA) _k=k ;; '[B'|OB) _k=j ;; *) _k=x ;; esac
    fi
    case "$_k" in
      ''|' ') break ;;
      k) [ "$ASK_PICK" -le 1 ] || ASK_PICK=$((ASK_PICK - 1)) ;;
      j) [ "$ASK_PICK" -ge $# ] || ASK_PICK=$((ASK_PICK + 1)) ;;
      [1-9]) if [ "$_k" -le $# ]; then ASK_PICK="$_k"; printf '\033[%sA' $# >/dev/tty; _ask_draw "$@"; break; fi; continue ;;
      *) continue ;;
    esac
    printf '\033[%sA' $# >/dev/tty; _ask_draw "$@"
  done
  stty "$_old" </dev/tty; printf '\033[?25h' >/dev/tty
  trap - INT TERM
}

_ask_draw() {
  _i=1
  for _o in "$@"; do
    if [ "$_i" -eq "$ASK_PICK" ]; then printf '\r\033[K  \033[1m> %s) %s\033[0m\n' "$_i" "$_o"
    else printf '\r\033[K    %s) %s\n' "$_i" "$_o"; fi
    _i=$((_i + 1))
  done >/dev/tty
}
