---
name: trim
description: Do a simplification pass over the current diff that leaves less code. Use when the user invokes trim.
disable-model-invocation: true
---

# Trim

Do a pass through the current diff and look for simplifications that result in
net less code. The diff is the branch's changes against its base plus any
uncommitted work, unless the user names something else.

Remove or collapse:

- Overdefensive validation: checks for conditions already asserted earlier, or
  that would surface as an acceptable error downstream anyway.
- Overly generalized functions, and small helpers used only once.
- Tests that are redundant or not valuable enough to keep.

Make the changes, keep behavior the same, and run the relevant tests. There may
be nothing worth cutting. If so, just say so.
