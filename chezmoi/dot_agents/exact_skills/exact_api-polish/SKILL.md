---
name: api-polish
description: Do an API and inline documentation pass over the current diff, as if it were public developer documentation, and make names idiomatic. Use when the user invokes api-polish.
disable-model-invocation: true
---

# API polish

Do an API and documentation pass, inline, over all of the current diff. The
diff is the branch's changes against its base plus any uncommitted work, unless
the user names something else.

Documentation: write it in the language's idiomatic doc style (for Go, doc
comments that start with the identifier's name), as if it were going to be
released as public developer documentation. Aim for high quality, readable,
well explained, uncomplicated docs. Avoid em dashes, overuse of semicolons, and
jargon. Document behavior and contracts a caller needs, not the implementation.

Names: make sure every new or changed variable, function, type, and package
name is idiomatic for the language (for Go, idiomatic Go). Rename where it
helps and update every caller.

Keep behavior unchanged. Run the build and tests after renaming.
