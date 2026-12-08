---
name: review-comments
description: Use when a PR gets review comments or the user asks to handle PR feedback. Fix, decline or defer each one, reply on its thread, then resolve it.
---

# Review comments

No comment stays silent. The reviewer must see, per thread, what happened and why (ADR 0060).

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
   | Needs you | a decision for the user, or declining a security finding | do not reply or resolve; ask the user |

3. Push all fixes in one commit or a few, then reply. The commit link must exist before the reply.
4. Reply and resolve in one step: `threads.sh done <comment-id> "<text>"`. Write in the `communicate` style: short, factual, no thanks or apologies. Use it for Fixed, Declined, Deferred and Answered threads.
5. A reply closes the thread. If the user should still decide, the thread is "Needs you": no reply, no resolve. Do not reply "I asked the owner" and leave it open; decline or defer it with your reason, resolve it, and tell the user.
6. For a comment in the PR conversation (not a code thread), answer in one conversation comment that covers each point. It cannot be resolved.
7. Re-request review from a reviewer who asked for changes. Update the PR description if the change altered it (`pr` skill).
8. Run `sh .agents/scripts/review-replies.sh` (REST): it lists every thread with no reply, also those GitHub resolved after your push (outdated, or a bot finding the push fixed). Reply on each; they count too. Only "Needs you" threads may be left. Report to the user: counts per outcome, and every "Needs you" item.

## Rules

- Verify a bot's finding before you act on it. A wrong finding is Declined, with what you checked.
- Every thread gets a reply, however it was resolved; the required `review-replies` check fails until it has one. Never leave a thread you replied to open.
- Never resolve a "Needs you" thread. The user decides.
