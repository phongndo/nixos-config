# nix-config

nix-darwin for the Macs **y** and **a** and NixOS for **z**, with Home Manager for dp. Clone to `~/nix-config`.

- New MacBook **y**: install Determinate Nix and Homebrew, then run `bin/bootstrap y`.
- New Mac mini **a**: set the local hostname to `a`. Install Apple Command Line Tools, Determinate Nix and Homebrew. From the mini’s `~/nix-config` checkout as `dp`, run `bin/bootstrap a` over SSH.
- Update a host: `bin/sync` (needs a clean `main`), or `hm` to switch to the checkout as it is.
- Update everything: `nix flake update`, then commit, push, and run `bin/sync` on each host.
- Steps Nix can't do (secrets, sign-ins) are commented where they apply: `git grep Manual:`.

## Agent instructions

Codex, Claude Code, OpenCode, Antigravity (agy), Pi, fx and GitHub Copilot share
[the prompt](chezmoi/dot_agents/AGENTS.md.tmpl) and
[personal skills](chezmoi/dot_agents/exact_skills). Home Manager runs chezmoi
to render the hostname, OS and architecture in `~/.agents/AGENTS.md`. After a
prompt change, run `chezmoi apply ~/.agents/AGENTS.md` and start a new session.

Chezmoi installs personal skills into `~/.agents/skills` and links only those
skills into Claude Code. Tool installations such as Rex and Yin stay local.
Run `rex skill setup --session-naming=true` on a new host to install Rex's
skill and hooks.

### Skills in ChatGPT

The private **Skills** plugin carries the same workflows to ChatGPT on the web.
In a new chat, select `@Skills` and name the workflow. Workflows that use a
checkout or shell still need access to those tools. On y, a and z, Chezmoi
disables the matching `skills:…` entries in Codex. Each skill appears once
under its local name, such as `$research`, and stays available offline.

Edit the [personal skills](chezmoi/dot_agents/exact_skills), bump the version in
[plugin.json](config/skills/plugin.json) and commit both. From one signed-in
machine, run `bin/sync-skills` to update the existing personal plugin, then
`bin/sync-skills --check` to compare the downloaded files with HEAD. The normal
host sync applies the local files and never uploads to ChatGPT.

For a first install, `bin/sync-skills --zip ~/Downloads/skills.zip` builds an archive for
private upload in [ChatGPT Plugins](https://chatgpt.com/plugins). It includes
only the manifest, NOTICE, skill instructions and invocation policies.

### Project shells

Review each checkout's `.envrc` and approve it with `direnv allow`. A typical
flake needs only `use flake`. Start the agent in that checkout and run tools
directly. Keep named shells such as `nix develop .#browser -c …` for their
extra dependencies.

[direnv-instant](https://github.com/Mic92/direnv-instant) loads interactive
zsh and Bash prompts in the background. In Rex, a slow load opens a temporary
pane. The agent aliases use `direnv exec .` once at launch so an agent can
start immediately after `cd` and still get the correct tools.

For a separate Rex pane, `rex run -s "$session_id" --cwd "$PWD" -- codex`
works without a prefix. Command shells use zsh's synchronous direnv export
at startup and on directory changes. Claude Code, Pi and OpenCode use this
same zsh. With a harness that skips shell startup, run commands from the
target checkout or use `direnv exec .` for a batch. Check a project binary
with `command -v` and its version after switching worktrees.

nix-direnv caches flakes. Files under `nix/` are watched with the flake and
lockfile. Add `watch_file` before `use flake` for other imported inputs.

## Remote Mac mini

Start with `ssh dp@a.local` on the LAN. The mini stays awake with its display off. macOS manages Remote Login, Screen Sharing and FileVault. Keep Karabiner and Rex bindings on the controller. Both Macs use the same SSG layout and shortcuts once desktop sync has run.

The mini follows the MacBook’s Homebrew list, with extra desktop apps and no automatic cleanup. Nix installs Sioyek on the mini because Homebrew disabled new installations. Launch it from Nix Apps or run `sioyek`. It shares appearance, key repeat, tap to click and Dock auto-hide. The remaining settings in `machines/darwin/mini.nix` capture the MacBook’s Dock pins, empty folder section, icon sizes, glass tint, Spaces, clock, Finder, window tiling, widgets, gestures and pointer preferences. These preferences are a snapshot. Some take effect at the next login. Wallpaper stays local.

1. In Screen Sharing, sign in to Tailscale. Check that the mini appears as `a`. Verify its SSH host key and test `ssh -o BatchMode=yes dp@a hostname` from the MacBook. Use its Tailscale IP if MagicDNS is unavailable.
2. Test `rex -S ssh://dp@a ls`. To save the connection to your Rex home, run `rex hosts add a ssh://dp@a` once, then `rex -S a ls`. Rex can start the server over SSH using the CLI in `~/.local/bin`. The shared agent setup uses the Rex CLI and hooks. No public Rex listener is needed.
3. Check `codex --version` in a fresh session. Review the agent access defaults and sign in separately to the CLIs and Executor. For Dot on the mini's desktop, open ChatGPT there and approve the desired computer access. Sign in to Messages for iMessage. Keep the session logged in for GUI work.
4. After signing in to the App Store, use `mas install 937984704 1444383602 497799835` for Amphetamine, Goodnotes and Xcode. Use `brew install --cask league-of-legends` and finish the Riot installer in Screen Sharing.
5. Install MATLAB R2026a and IB Gateway 10.46 separately from their vendors. The MacBook's CKAN is unsigned and super.engineering failed code signature verification. Use verified releases for these. Claude Code creates its own URL handler. No app logins, license files, private keys or browser profiles are transferred.

Select Helium in System Settings → Desktop & Dock → Default web browser. Home Manager provides six external extension manifests for Helium on the mini. Review the extension prompts after opening Helium. The browser may require installing them from the Chrome Web Store. Configure LeechBlock and any userscripts separately.

After a reboot, unlock FileVault locally if prompted. SSH and Screen Sharing depend on macOS having started.


## Desktop sync

From y, run `bin/sync-desktop` with both checkouts current, dp signed in on a, and Tailscale connected. It checks the SSH host key, compares the helper and SSG config on both hosts, and applies a snapshot of selected Alfred, Hex, Rex, CleanShot, Skim and BetterDisplay preferences. It installs the pinned signed SSG release on a if missing, links the existing Lua config and starts the login service. It can transfer the active Cohere model over SSH after checking its digest. A first transfer is about 2.4 GB.

Backups of changed settings stay on a under `~/Library/Application Support/Desktop sync/Backups`. Keep account access, app licenses, clipboard contents, microphones, recordings, hardware profiles, browser data and TCC permissions local. Approve the apps you want to use in System Settings. Relaunch affected apps or sign in again for changes to take effect.

Run `bin/check-executor` on a Mac to check each harness entry and test one real MCP connection using the shared launcher. Provision Executor on each host using the launcher's instructions. For remote sessions, add `ssh://dp@a` and `ssh://dp@z` to the desktop Remote Hosts list and test `rex -S a ls` and `rex -S z ls`. CLI host labels and the desktop list can differ.
