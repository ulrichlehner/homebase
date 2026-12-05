---
id: 0014
title: Scannable PR text
check: grep -q '^- \*\*Result:\*\*' .github/pull_request_template.md && grep -q '^## Notes' .github/pull_request_template.md
---

# 0014 Scannable PR text

PR descriptions now lead with a bold summary (Result, Needs you, Next), start each change with its area in bold, start each check with its result in bold, and keep Spec, Risk, Migration and Depends on in a Notes section (`pr` skill, ADR 0053 upstream). The `pr-text` check enforces it.

## Do

1. Bring `.github/pull_request_template.md` up to the kit template. Keep project additions that do not contradict it.
2. Update the description of every open PR you opened to the new format, so its `pr-text` check passes.

## Check

The PR template starts with `- **Result:**` and has a Notes section.

## In the PR

One line: PR template now leads with a bold summary.
