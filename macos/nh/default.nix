{ config, ... }:
{
  programs.nh = {
    darwinFlake = "${config.home.homeDirectory}/PDE";

    # user-level only; on NixOS the system nh module cleans as root
    clean = {
      enable = true;
      dates = "daily";
      extraArgs = "--keep 3";
    };
  };
}
