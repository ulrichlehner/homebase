#!/bin/sh
# PostToolUse hook (Bash), wired in .claude/settings.json and .codex/hooks.json.
#
# After a successful `git push` it reminds the agent, in its own context,
# to bring the branch's open pull request up to date (`pr` skill, rule 11).
# A PR opened in the GitHub UI is filled from the first commit message and
# goes stale with every later push; a rule alone was skipped, so the
# reminder comes at the moment it applies. Silent for every other command.
input="$(cat)"
# Match the command only: the payload also carries the command's output,
# which can mention "push". tool_response follows tool_input, so cut it off.
command="$(printf '%s' "$input" | tr '\n' ' ' | sed -E 's/"tool_response".*//; s/.*"command": *"//; s/(([^"\\]|\\.)*)".*/\1/')"
case "$command" in
  *'git push'* | *'git -C '*' push'* | *'git -c '*' push'*) ;;
  *) exit 0 ;;
esac
# A rejected or empty push changed nothing on the remote.
case "$input" in
  *'[rejected]'* | *'failed to push'* | *'Everything up-to-date'*) exit 0 ;;
esac

# Claude Code sets CLAUDE_PROJECT_DIR; Codex sets no variable but sends the session's cwd in the payload.
dir="${CLAUDE_PROJECT_DIR:-}"
[ -n "$dir" ] || dir="$(printf '%s' "$input" | tr '\n' ' ' | sed -E 's/"tool_response".*//' | sed -n -E 's/.*"cwd": *"(([^"\\]|\\.)*)".*/\1/p')"
cd "${dir:-.}" 2>/dev/null || exit 0
branch="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)"

msg="You pushed branch ${branch}. If it has an open pull request (also one opened in the GitHub UI), bring its title and description up to the current result with the pr skill, without being asked. If there is none, do not open one unless asked."
printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"}}\n' "$msg"
exit 0
