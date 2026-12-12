# nix-config

nix-darwin for the Macs **y** and **a** and NixOS for **z**, with Home Manager for dp. Clone to `~/nix-config`.

- New MacBook **y**: install Determinate Nix and Homebrew, then run `bin/bootstrap y`.
- New Mac mini **a**: set the local hostname to `a`. Install Apple Command Line Tools, Determinate Nix and Homebrew. From the mini’s `~/nix-config` checkout as `dp`, run `bin/bootstrap a` over SSH.
- Update a host: `bin/sync` (needs a clean `main`), or `hm` to switch to the checkout as it is.
- Update everything: `nix flake update`, then commit, push, and run `bin/sync` on each host.
- Steps Nix can't do (secrets, sign-ins) are commented where they apply: `git grep Manual:`.

## Remote Mac mini

Start with `ssh dp@a.local` on the LAN. The mini stays awake with its display off. macOS manages Remote Login, Screen Sharing and FileVault. Keep the MacBook's custom Karabiner, window manager and Rex bindings on the controller.

The mini follows the MacBook’s Homebrew list, with extra desktop apps and no automatic cleanup. Nix installs Sioyek on the mini because Homebrew disabled new installations. Launch it from Nix Apps or run `sioyek`. It shares appearance, key repeat, tap to click and Dock auto-hide. The remaining settings in `machines/darwin/mini.nix` capture the MacBook’s Dock pins, empty folder section, icon sizes, glass tint, Spaces, clock, Finder, window tiling, widgets, gestures and pointer preferences. These preferences are a snapshot. Some take effect at the next login. Wallpaper stays local.

1. In Screen Sharing, sign in to Tailscale. Check that the mini appears as `a`. Verify its SSH host key and test `ssh -o BatchMode=yes dp@a hostname` from the MacBook. Use its Tailscale IP if MagicDNS is unavailable.
2. Test `rex -S ssh://dp@a ls`. To save the connection to your Rex home, run `rex hosts add a ssh://dp@a` once, then `rex -S a ls`. Rex can start the server over SSH using the CLI in `~/.local/bin`. The shared agent setup uses the Rex CLI and hooks. No public Rex listener is needed.
3. Check `codex --version` in a fresh session. Review the agent access defaults and sign in separately to the CLIs and Executor. For Dot on the mini's desktop, open ChatGPT there and approve the desired computer access. Sign in to Messages for iMessage. Keep the session logged in for GUI work.
4. After signing in to the App Store, use `mas install 937984704 1444383602 497799835` for Amphetamine, Goodnotes and Xcode. Use `brew install --cask league-of-legends` and finish the Riot installer in Screen Sharing.
5. Install MATLAB R2026a and IB Gateway 10.46 separately from their vendors. The MacBook's CKAN is unsigned and super.engineering failed code signature verification. Use verified releases for these. Claude Code creates its own URL handler. No app logins, license files, private keys or browser profiles are transferred.

Select Helium in System Settings → Desktop & Dock → Default web browser. Home Manager provides six external extension manifests for Helium on the mini. Review the extension prompts after opening Helium. The browser may require installing them from the Chrome Web Store. Configure LeechBlock and any userscripts separately.

After a reboot, unlock FileVault locally if prompted. SSH and Screen Sharing depend on macOS having started.
