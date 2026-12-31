{ pkgs, ... }:
{
  imports = [
    ./devtools
    ./gemini
    ./git
    ./mise
    ./nh
    ./cache
    ./starship
    ./zsh

    ../common/devenv
    ../common/direnv
    ../common/fastfetch
    ../common/glow
    ../common/jnv
    ../common/jqp
    ../common/nvim
    ../common/starship
    ../common/tabiew
    ../common/taskwarrior
    ../common/television
    ../common/tmux
    ../common/workmux
    ../common/worktrunk
    ../common/yazi
    ../common/zellij
  ];

  home = {
    username = "khalil";
    homeDirectory = "/home/khalil";
    stateVersion = "26.05";

    packages = with pkgs; [
      rtk
      coreutils
      wl-clipboard
      xclip
      nerd-fonts.jetbrains-mono
    ];

  };

  fonts.fontconfig.enable = true;

  targets.genericLinux.enable = true;

  programs.home-manager.enable = true;
}
