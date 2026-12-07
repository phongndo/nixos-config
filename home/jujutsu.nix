# Jujutsu (jj) for y and z. Git's identity in ~/.gitconfig is set by hand on
# each host; keep this one matching it.
_:

{
  programs.jujutsu = {
    enable = true;
    settings.user = {
      name = "phongndo";
      email = "me@phongndo.com";
    };
  };
}
