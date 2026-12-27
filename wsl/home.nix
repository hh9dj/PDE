{ pkgs, ... }:
{
  imports = [
    ./cliphist
    ./git
    ./nh
    ./starship
    ./zsh

    ../common/devenv
    ../common/direnv
    ../common/fastfetch
    ../common/glow
    ../common/jnv
    ../common/jqp
    ../common/mise
    ../common/nvim
    ../common/starship
    ../common/tabiew
    ../common/taskwarrior
    ../common/television
    ../common/tmux
    ../common/yazi
    ../common/zellij
    ../common/workmux
    ../common/worktrunk
  ];

  home = {
    username = "khalil";
    homeDirectory = "/home/khalil";
    stateVersion = "26.05";

    packages = with pkgs; [
      rtk
      wl-clipboard
      xclip
    ];
  };

  targets.genericLinux.enable = true;

  programs.home-manager.enable = true;
}
