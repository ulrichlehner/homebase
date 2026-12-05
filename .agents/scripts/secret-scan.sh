#!/bin/sh
# Scan for secrets with gitleaks (ADR 0034). CI runs the same scan on every PR.
#
#   sh .agents/scripts/secret-scan.sh            staged changes (run before each commit)
#   sh .agents/scripts/secret-scan.sh --all      the whole git history (once, when adopting)
#   sh .agents/scripts/secret-scan.sh FILE       a text you will publish, e.g. an upstream issue body
#
# Uses gitleaks from PATH (the sandbox has it), else runs it through ./agent. Exit 1 on a finding.
set -eu
if command -v gitleaks >/dev/null 2>&1; then gl() { gitleaks "$@"; }
elif [ -x ./agent ] && AGENT_NO_INSTALL=1 ./agent doctor >/dev/null 2>&1; then gl() { AGENT_NO_INSTALL=1 ./agent gitleaks "$@"; }
else echo "secret-scan: gitleaks not available here (CI still scans every PR)."; exit 0
fi
case "${1:-}" in
  "") gl git --pre-commit --staged --redact --no-banner . ;;
  --all) gl git --redact --no-banner . ;;
  -h|--help) sed -n '3,8p' "$0" ;;
  *) gl stdin --redact --no-banner < "$1" ;;
esac
