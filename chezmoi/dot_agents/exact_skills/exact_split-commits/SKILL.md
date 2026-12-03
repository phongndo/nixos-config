---
name: split-commits
description: Break the current work into a stack of incremental, reviewable commits. Use when the user invokes split-commits.
disable-model-invocation: true
---

# Split commits

Break this work into incremental commits, each on top of the one before.

- Not too small, and not one mega commit either.
- Each commit ships one reviewable increment of work and builds and passes
  tests on its own.
- Order them so a reviewer can read the stack from bottom to top.

Make the commits, then list them one line each. Do not push, and do not
rewrite commits that are already pushed unless the user says to.
