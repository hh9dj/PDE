{ config, ... }:
let
  pdeFlake = "${config.home.homeDirectory}/PDE";
in
{
  programs.nh = {
    enable = true;
    flake = pdeFlake;
  };
}
