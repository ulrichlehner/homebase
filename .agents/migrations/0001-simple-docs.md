---
id: 0001
title: Simple docs
check: sh .agents/scripts/docs-check.sh
---

# 0001 Simple docs

The README and `docs/` must work for a reader who remembers little (`write-docs` skill).

## Do

1. Rewrite `README.md` with the `write-docs` skill and its skeleton. Keep the meaning.
2. Move details out of the README into `docs/`. Link them.
3. Apply the same rules to `docs/` (not `docs/adr/`).

## Check

`sh .agents/scripts/docs-check.sh` passes.

## In the PR

One line per doc: what moved where.
