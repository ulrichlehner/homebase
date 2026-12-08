---
name: retro
description: Use when the user corrects the same behaviour twice or says "always/never", after a large change, or when the playbook is wrong (script bug, contradiction, missing step).
---

# Retro

The playbook improves from real problems. Keep rules few and short.

## Project lessons

1. Name the behaviour in one line: what the agent did, and what the user wanted.
2. Pick the strongest enforcement: a check (test, lint, CI step, hook), else a skill change, else one line in AGENTS.md if every session needs it.
3. Project only: edit `AGENTS.md` above the `agent-playbook` block, or a project skill. Never edit files listed in `.agents/playbook.lock`.
4. Show the user the change as a diff, with the reason in one line. Apply it after the user agrees.

## Playbook problems: report upstream

Report when the cause is in the playbook, not in this project:

- a managed script, check or workflow fails because of its own bug;
- two playbook rules, or a rule and a check, contradict each other, or a harness keeps beating a rule;
- a skill misses a step the task needed, or a step is wrong for a common setup;
- the user corrects a behaviour that the playbook caused;
- you are about to edit a managed file or add a local override to get around the playbook.

Not: project-only needs, one-off mistakes, questions. Do it yourself, without asking first (ADR 0058):

1. `sh .agents/scripts/upstream-report.sh find <3-5 key words>`. If an issue matches, use `add <number> <file>` below instead of `new`.
2. Write the body to a temp file: problem, where it happens (playbook file and version), proposed fix in words. The repo is public: describe the general case. Replace project names, code, paths, people, hosts and data with generic words.
3. `sh .agents/scripts/upstream-report.sh new "<area>: <problem in one line>" <file>`. It refuses text with a private detail or secret: reword and run it again, never send around it.
4. Tell the user in one line with the link it prints. If it printed a prefilled link instead, that line asks the user to open it; keep the link whole, as a Markdown link, so the body stays in it.
5. Work around the problem in the project only where the playbook allows it (above the block, a project skill), and say so in the report.

## Limits

- AGENTS.md stays short. If a new line makes it longer than 60 lines in total, move detail into a skill.
- Do not add a rule for a one-time mistake.
- Remove a rule when a check now enforces it.
