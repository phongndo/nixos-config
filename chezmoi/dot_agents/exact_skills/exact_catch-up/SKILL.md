---
name: catch-up
description: Re-orient the user in the current thread after time away, with or without a PR. Use when the user invokes catch-up, says "catch me up" or "im back" without a new task, or has lost track of where this thread stands.
---

# Catch up

The user keeps many long-running threads open and has lost the context of this
one. Get them oriented in 15 seconds.

Check the live state before answering, since earlier output may be stale. Look
at whatever this thread touched: running jobs and panes, changed files,
branches, other machines. Skip what doesn't apply without mentioning it.

If the work has a branch or PR, fetch and check whether it merged or closed,
its CI and reviews, and any unanswered comments. Check whether the base branch
or someone else's PR has overtaken it. Recommend continuing, reworking, or
dropping it.

Change nothing beyond that fetch. Pushing, rebasing, commenting, closing,
stopping jobs, and cleaning up all wait until the user picks a next step.

Reply in plain English. Assume they remember none of the names or labels used
in this thread. If the work is finished or no longer needed, say that first.
Keep each bullet to one or two short lines, and cut anything they don't need
to choose a next step.

- **Goal:** what they asked for and why, in one sentence.
- **Since you left:** what finished, changed, or failed since their last
  message before this one.
- **Right now:** what is running, uncommitted, unpushed, or in review, and
  where. Link the PR if there is one.
- **Needs you:** decisions, passwords, or testing only they can do, or
  "nothing".
- **Next:** one recommended step.

If the user passed arguments, focus on that part of the thread.
