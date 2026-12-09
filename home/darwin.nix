# Home Manager settings for macOS y only.
{
  config,
  hosts,
  pkgs,
  ...
}:

let
  inherit (config.lib.dotfiles) writable;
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
    "ssg/init.lua" = writable "config/ssg/init.lua";
  };
}
