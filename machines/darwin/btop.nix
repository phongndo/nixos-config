# macOS hides other users' process stats from everyone but root, so btop shows
# system processes at zero. Run it setuid root, a mode btop supports: it holds
# root only while collecting. The Nix store can't hold setuid files, so
# activation keeps a root-owned copy that only admins can run.
{ lib, pkgs, ... }:

let
  setuid = "/usr/local/libexec/btop";
in
{
  system.activationScripts.postActivation.text = ''
    ${pkgs.coreutils}/bin/install -d -o root -g wheel -m 0755 ${dirOf setuid}
    ${pkgs.coreutils}/bin/install -o root -g admin -m 4750 ${pkgs.btop}/bin/btop ${setuid}
  '';

  home-manager.users.dp.home.packages = [
    # Takes precedence over the shared btop package's command.
    (lib.hiPrio (
      pkgs.writeShellScriptBin "btop" ''
        if [ -x ${setuid} ]; then
          exec ${setuid} --themes-dir ${pkgs.btop}/share/btop/themes "$@"
        fi
        exec ${pkgs.btop}/bin/btop "$@"
      ''
    ))
  ];
}
