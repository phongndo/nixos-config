# Home Manager settings for macOS y only.
{
  config,
  hosts,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.lib.dotfiles) immutable writable;
  home = config.home.homeDirectory;

  # launchd restarts the daemon after any exit: at login it can exit cleanly
  # before Accessibility or Secure Keyboard Entry is ready. Home Manager waits
  # for the Nix store before starting it.
  agent = name: args: {
    enable = true;
    config = {
      Label = "com.dp.${name}";
      ProgramArguments = [ (lib.getExe pkgs.${name}) ] ++ args;
      EnvironmentVariables = {
        PATH = "${config.home.profileDirectory}/bin:/usr/bin:/bin:/usr/sbin:/sbin";
        # skhd runs bindings through "$SHELL -c". dash skips user shell startup,
        # starts faster than bash 3.2, and execs a lone command instead of forking.
        SHELL = "/bin/dash";
      };
      KeepAlive = true;
      ProcessType = "Interactive";
      RunAtLoad = true;
      ThrottleInterval = 5;
      StandardOutPath = "${home}/Library/Logs/${name}.log";
      StandardErrorPath = "${home}/Library/Logs/${name}.log";
    };
  };
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "github.com" = {
        IdentityFile = "~/.ssh/id_ed25519";
        AddKeysToAgent = "yes";
        UseKeychain = "yes";
      };

      z = {
        HostName = hosts.z.address;
        User = "dp";
        IdentityFile = "~/.ssh/id_ed25519";
        IdentitiesOnly = true;
        AddKeysToAgent = "yes";
        UseKeychain = "yes";
      };
    };
  };

  programs.browserpass = {
    enable = true;
    browsers = [ "chrome" ];
  };

  home = {
    shellAliases.hm = "sudo darwin-rebuild switch --flake \"$HOME/nix-config#y\"";

    packages = with pkgs; [
      browserpass
      pass
      pinentry_mac
      skhd
      yabai
    ];

    # ~/code/llvm-dev's justfile reads these. y's 16 cores, not its 64 GiB,
    # limit LLVM builds, so compiles, links, and tests can all run wide.
    sessionVariables = {
      LLVM_JOBS = "16";
      LLVM_LINK_JOBS = "4";
      LLVM_TEST_JOBS = "16";
    };
  };

  xdg.configFile = {
    "karabiner/karabiner.json" = writable "config/karabiner/karabiner.json";
    "skhd/focus-app" = immutable ../config/skhd/focus-app;
    "skhd/mark" = immutable ../config/skhd/mark;
    "skhd/skhdrc" = (immutable ../config/skhd/skhdrc) // {
      # skhd's watcher can miss Home Manager replacing a Nix-store symlink.
      # Restart it after linking the new config; leave stopped daemons stopped.
      # Not `skhd --reload`: it signals the pid in /tmp/skhd_$USER.pid, which
      # macOS's periodic /tmp cleanup deletes, failing the whole activation.
      onChange = ''
        if /usr/bin/pgrep -u "$(/usr/bin/id -u)" -x skhd >/dev/null; then
          /bin/launchctl kickstart -k "gui/$(/usr/bin/id -u)/com.dp.skhd" || true
        fi
      '';
    };
    "yabai/yabairc" = immutable ../config/yabai/yabairc;
  };

  launchd.agents = {
    skhd = agent "skhd" [
      "-c"
      "${config.xdg.configHome}/skhd/skhdrc"
    ];
    yabai = agent "yabai" [
      "--config"
      "${config.xdg.configHome}/yabai/yabairc"
    ];
  };
}
