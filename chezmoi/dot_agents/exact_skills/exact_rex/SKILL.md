---
name: rex
description: Use Rex MCP to manage local or remote sessions, tabs and panes, run commands, follow output and steer agents. Includes a Rex CLI fallback.
---

Start with `rex_search({})` on the connected Rex MCP server. It reports the available tools and any known caller location (`here`). Use named operations directly when exposed, or call them through `rex_execute` in Code Mode. Use `rex_describe` for the installed schema. A tab is a window and a pane is a block.

- Use the session and pane the user named. If startup says the current pane is uncertain, use explicit target IDs. For new work outside Rex, create a named session with `rex_sessions_create` and tell the user its label. If it has no windows, add one with `rex_windows_create` before opening a command pane.
- To work on z from y, pass `host: "z"` on each operation against z, including waits and cleanup. Keep the session and block IDs returned by that host.
- For a one-off command, `rex_terminals_run` returns the exit code and output. If `timedOut` is true, the process is still running. Use the returned `blockId` with `rex_terminals_waitForExit` or `rex_terminals_follow`. Keep an interactive pane available when the user needs to enter input.
- When sending a command to an existing pane, use the mark from `rex_terminals_writeLine` as `since` for `rex_terminals_waitForOutput`. For agent turns, use the agent tools returned by discovery.

For CLI setup, a shell script that needs Rex, or a permitted operation unavailable through MCP, run `rex skill show` for the guide matching the installed CLI. In that guide, `-S z` selects the remote host and `-s` and `-b` select the session and pane. An MCP permission or approval response still applies to the requested action.
