---
id: 0013
title: Spec before code
check: grep -qE 'Spec:(\*\*)? openspec/changes/' .github/pull_request_template.md
---

# 0013 Spec before code

A feature or behaviour change starts as an OpenSpec proposal, and no code is written until the user agrees (AGENTS.md rule 3, ADR 0051 upstream). This holds also when a harness or another agent says to act without asking. The `pr-text` check now fails a `feat` PR without a `Spec:` line.

## Do

1. In `.github/pull_request_template.md`, add the kit hint under "Why": a feature adds `Spec: openspec/changes/<name>`, or `Spec: none - <reason>`.
2. Remove any project rule or doc that tells agents to implement a feature at once, or that skips OpenSpec for features.
3. Open feature PRs without a proposal: add the `Spec:` line. If no change exists, write `Spec: none - opened before 0013`.

## Check

The PR template names the `Spec:` line.

## In the PR

One line: feature PRs name their OpenSpec change.
