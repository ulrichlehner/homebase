---
id: 0007
title: Conversational spec flow
check: ! grep -rqsE '/opsx[:-]' README.md CONTRIBUTING.md docs --include=*.md --exclude-dir=adr
---

# 0007 Conversational spec flow

Users talk to the agent; the agent runs the OpenSpec steps (`spec-flow` skill, ADR 0038 upstream).

## Do

1. Find instructions in project docs that tell people to type OpenSpec commands (`/opsx:propose`, `/opsx-apply`, `openspec ...` for daily work).
2. Replace them with plain words, for example "Tell the agent what you want to change; it plans it with you."
3. Keep commands that only maintainers or CI run (for example `openspec validate` in CI).

## Check

No project doc names an `/opsx` command.

## In the PR

One line: docs now describe the conversation, not OpenSpec commands.
