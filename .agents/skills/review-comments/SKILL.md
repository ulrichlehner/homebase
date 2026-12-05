---
name: review-comments
description: Address every review comment on a pull request - fix, decline or defer it, reply on its thread with what changed or why not, then resolve the thread. Use when a PR gets review comments or the user asks to handle PR feedback.
---

# Review comments

No comment stays silent. The reviewer must see, per thread, what happened and why (ADR 0021).

## Steps

1. List the open threads: `sh .agents/skills/review-comments/threads.sh list` (current branch's PR, or pass `<pr-number>`).
   Also read the PR conversation and review summaries: `gh pr view --comments`.
2. Decide per thread. One outcome each:

   | Outcome | When | Reply |
   | --- | --- | --- |
   | Fixed | the comment is right | `Fixed in <commit link>: <what changed>.` |
   | Declined | the comment is wrong or out of proportion | `Not changed: <reason, with evidence>.` |
   | Deferred | right, but out of scope | `Deferred to #<issue>: <why not here>.` Open the issue first. |
   | Answered | a question, no change | the answer, in 1-3 lines |
   | Needs you | a decision for the user, or a security finding | do not reply or resolve; ask the user |

3. Push all fixes in one commit or a few, then reply. The commit link must exist before the reply.
4. Reply on the thread: `threads.sh reply <comment-id> "<text>"`. Write in the `communicate` style: short, factual, no thanks or apologies.
5. Resolve the thread: `threads.sh resolve <thread-id>`. Resolve only Fixed, Declined, Deferred and Answered threads.
6. For a comment in the PR conversation (not a code thread), answer in one conversation comment that covers each point. It cannot be resolved.
7. Re-request review from a reviewer who asked for changes. Update the PR description if the change altered it (`pr` skill).
8. Report to the user: counts per outcome, and every "Needs you" item.

## Rules

- Verify a bot's finding before you act on it. A wrong finding is Declined, with what you checked.
- Never resolve a thread without a reply.
- Never resolve a "Needs you" thread. The user decides.
