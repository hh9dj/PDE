{ config, ... }:
{
  programs.nh.osFlake = "${config.home.homeDirectory}/PDE";
}
