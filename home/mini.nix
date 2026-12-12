{
  config,
  hosts,
  pkgs,
  ...
}:

let
  desktop = import ./darwin.nix { inherit config hosts pkgs; };
in
{
  # Share browser tools without y's SSH identities, CPU limits or bindings.
  programs.browserpass = desktop.programs.browserpass;
  home = {
    inherit (desktop.home) packages;
    shellAliases.hm = "sudo darwin-rebuild switch --flake \"$HOME/nix-config#a\"";
  };

  # Keep the MacBook's global shortcuts on the controlling client.
  xdg.configFile."rex/init.lua".enable = false;
}
