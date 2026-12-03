---
name: handoff
description: Write the agreed plan up as a copy-paste markdown prompt for another capable agent. Use when the user invokes handoff.
disable-model-invocation: true
---

# Handoff prompt

The user has agreed a plan in this conversation. Write a handoff prompt for
another highly capable, trusted agent to carry it out. The user will copy and
paste it themselves, so do not start an agent or send it anywhere.

Return it as one markdown artifact if the harness has them. Otherwise return it
in a single fenced block with nothing else to copy around it, and use a four
backtick fence so code blocks inside the prompt do not end it early.

Give the agent what it cannot see: the goal, the agreed
plan and the decisions behind it, the relevant files, paths, and commands, what
was ruled out, and how to tell it is done. Reference existing specs, issues,
and commits by path or URL instead of restating them. Leave out secrets.

Do not be overly defensive. Trust the agent: state the goal and the
constraints that matter, and leave the how to it.

If the user passed arguments, treat them as what the next agent should focus on.
