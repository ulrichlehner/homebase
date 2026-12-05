---
name: adr
description: Write an Architecture Decision Record in MADR 4.0 format in docs/adr/. Use when a decision is hard to reverse, affects several parts of the system, chooses between real options, or when the user says "record this decision".
---

# ADR

Record a decision so a future agent or person knows what was chosen and why.

## When

Write an ADR when the decision:
- is expensive to reverse (data model, framework, public API, infrastructure, license), or
- chooses between at least two real options, or
- changes a rule in AGENTS.md or this playbook.

Do not write an ADR for a choice that a code review can easily change.

## How

1. Find the next number: the highest `docs/adr/NNNN-*.md` plus one.
2. Copy `docs/adr/0000-template.md` to `docs/adr/NNNN-<short-title-with-dashes>.md`.
3. Title: the decision as a short statement, for example "Use PostgreSQL for event storage".
4. Fill every section in short sentences. Max one page.
5. List at least two options. Include "do nothing" if it is a real option.
6. Status is `proposed` until the user accepts. Then set `accepted`.
7. To replace an ADR: set the old one to `superseded by NNNN` and link both ways. Never delete an ADR.
8. If the decision came from an OpenSpec change, link the change.
