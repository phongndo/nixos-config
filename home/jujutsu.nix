# Jujutsu (jj) for y and z. Git's identity in ~/.gitconfig is set by hand on
# each host; keep this one matching it.
{ unstablePkgs, ... }:

{
  programs.jujutsu = {
    enable = true;
    package = unstablePkgs.jujutsu; # Starship's jj modules can't read 0.41.
    settings.user = {
      name = "phongndo";
      email = "me@phongndo.com";
    };
  };
}
