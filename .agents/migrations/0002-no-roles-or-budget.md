---
id: 0002
title: No roles, model tiers or budget
check: test ! -e .agents/models.yaml && ! grep -qi 'budget' .agents/STATUS.md
---

# 0002 No roles, model tiers or budget

The playbook no longer defines sub-agent roles, model tiers or token budgets. The harness handles sub-agents. The update already removed the playbook's role files and the `orchestrate` skill.

## Do

1. Delete `.agents/models.yaml`. If it held a project choice, move it as one line into `AGENTS.md`, above the playbook block.
2. In `.agents/STATUS.md`, remove the "Budget used" column and any budget notes.
3. Remove references to roles, tiers, `orchestrate` or budgets from project docs and `AGENTS.md`.

## Check

`.agents/models.yaml` is gone, and `.agents/STATUS.md` has no budget.

## In the PR

One line: roles, tiers and budget removed.
