{
  config,
  hosts,
  lib,
  pkgs,
  ...
}:

let
  # Let Helium offer these Web Store extensions with its normal approval UI.
  # No browser history, extension storage or sign-in state is synced.
  extensions = [
    "aeblfdkhhhdcdjpifhhbdiojplfjncoa" # 1Password
    "blaaajhemilngeeffpbfkdjjoefldkok" # LeechBlock NG
    "cdglnehniifkbagbbombnjghhcihifij" # Kagi Search
    "dhdgffkkebhmkfjojejmpbldmpobfkfo" # Tampermonkey
    "fcoeoabgfenejglbffodgkkbkcdhcgfn" # Claude
    "hehggadaopoacecdllhhajmbjkdcmajg" # ChatGPT
  ];
  extensionFile = id: {
    name = "Library/Application Support/net.imput.helium/External Extensions/${id}.json";
    value.text = builtins.toJSON {
      external_update_url = "https://clients2.google.com/service/update2/crx";
    };
  };
  desktop = import ./darwin.nix { inherit config hosts pkgs; };
in
{
  # Share browser tools without y's SSH identities, CPU limits or bindings.
  programs.browserpass = desktop.programs.browserpass;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings.z = {
      HostName = hosts.z.address;
      User = "dp";
      IdentityFile = "~/.ssh/id_ed25519_z";
      IdentitiesOnly = true;
    };
  };

  home = {
    inherit (desktop.home) packages;
    file = builtins.listToAttrs (map extensionFile extensions);
    shellAliases.hm = "sudo darwin-rebuild switch --flake \"$HOME/nix-config#a\"";
  };

  xdg.configFile = {
    # Keep the MacBook's global shortcuts on the controlling client.
    "rex/init.lua".enable = false;

    # The shared btop settings with the mini's Wi-Fi port. macOS wraps the
    # traffic counters btop sees at 4 GiB, so it can't pick the port itself.
    "btop/btop.conf".source = lib.mkForce (
      pkgs.writeText "btop.conf" (
        builtins.replaceStrings [ ''net_iface = "en0"'' ] [ ''net_iface = "en1"'' ] (
          builtins.readFile ../config/btop/btop.conf
        )
      )
    );
  };
}
