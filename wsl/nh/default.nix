{ config, ... }:
{
  imports = [ ../../common/nh ];

  programs.nh = {
    homeFlake = "${config.home.homeDirectory}/PDE";

    # systemd is enabled in WSL, so the user timer works.
    clean = {
      enable = true;
      dates = "daily";
      extraArgs = "--keep 3 --keep-one";
    };
  };
}
