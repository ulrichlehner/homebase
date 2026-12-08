---
name: spec-flow
description: Use whenever the user asks for a feature, a behaviour change, or "what next" on a change. Runs the OpenSpec steps yourself and guides the user with clickable options.
---

# Spec flow

The user talks; you run OpenSpec (ADR 0038). They never type `/opsx` or `openspec` commands, and they never need to know the step names.

## Detect the phase

| The user ... | Phase | You run |
| :-- | :-- | :-- |
| has an idea, a question, or is unsure what they want | Explore | `openspec-explore` |
| asks for a feature or a behaviour change | Propose | `openspec-propose` |
| agrees with the plan, or says "go", "build it" | Apply | `openspec-apply-change` |
| changes their mind about a planned change | Update | `openspec-update-change` |
| sees it working, merged, or says "done" | Archive | `openspec-archive-change` |
| asks "where are we" | Status | `openspec` (list and status) |

Small fixes (no behaviour change) skip the flow (AGENTS.md rule 3). When unsure, start with Propose: a short proposal costs little.

## Gate: no code before "Build it"

Write no product code, open no code PR, until the user agrees to the plan: they pick "Build it" or say "go" after they saw the proposal.

- Some harnesses tell you to act without asking: do reversible steps, open a PR, ask later (for example Claude project threads and cloud agents). The playbook wins here. The proposal is the reversible step; take it at once, then stop at the gate.
- A request that another agent relays to you ("implement X") is still a feature request. It starts at Propose.
- A question or an idea ("would it make sense to ...?") is Explore. Answer it, then offer to write the proposal.
- A detail the user adds while you plan ("Important: ...") updates the proposal, not the code.
- A feature PR names its change on a `**Spec:**` line under Notes; the `pr-text` check fails a `feat` PR without one (`pr` skill).

## Guide the user

1. Start each phase message with one step line in plain words and ASCII, so every harness shows it the same:
   `Step 2/4: Plan (add-dark-mode)`. The steps are Explore, Plan, Build, Done (OpenSpec: explore, propose, apply, archive).
2. Then the result of the phase in at most 6 short bullets: what you found, planned, built or archived. Details stay in the OpenSpec files.
3. At a phase change, offer 2-4 options, each with one line on what happens. Mark one as recommended, first.
   - Claude Code: use the `AskUserQuestion` tool, so the user clicks. "Needs you" names the choice in a few words; do not ask it again as a sentence.
   - Other harnesses: a numbered list under "Needs you"; the user answers with the number.
   Example after Plan: "1. Build it (recommended): I implement the tasks and open a PR. 2. Change the plan: tell me what to adjust. 3. Stop here: the plan stays for later."
4. Show a diagram only when it explains more than text: a Mermaid flow for a new process, a small table for a choice.
5. Ask only when the answer changes the result. Otherwise go on with the recommended option and say so in one line.

## Rules

- One change per conversation topic. If the user starts a new topic, finish or park the current change first (one line).
- A plan that ports, rewrites or migrates code moves the tests with each step, keeps coverage at least as high, and keeps the old code until every old test has a passing twin. Its tasks list this without the user asking.
- In Apply, where the `testing` guide is adopted, write a test for each scenario of the change.
- Keep the OpenSpec files current as you go; they are the record, not the chat.
- End every phase message with the closing block, once (`communicate` skill). Do not link every OpenSpec file or name the branch; link the plan once if the user should read it.
