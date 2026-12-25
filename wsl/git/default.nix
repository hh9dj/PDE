{ lib, ... }:
{
  imports = [ ../../common/git ];

  # Work laptop: keep the name, drop the personal email from common/git.
  # Set the work identity per repo or in ~/.gitconfig.local.
  programs.git.settings.user = lib.mkForce {
    name = "khalil hadji";
  };
}
