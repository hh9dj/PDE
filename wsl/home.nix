{ pkgs, ... }:
{
  imports = [
    ./git
    ./nh
    ./zsh

    ../common/ai-harness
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
    ../common/workmux
    ../common/yazi
    ../common/zellij
  ];

  home = {
    username = "khalil";
    homeDirectory = "/home/khalil";
    stateVersion = "26.05";

    # WSLg (XWayland + Wayland): nvim unnamedplus, yazi wl-copy, tv, pi-agent.
    packages = with pkgs; [
      wl-clipboard
      xclip
    ];
  };

  # Standalone home-manager on a foreign (Ubuntu) distro.
  targets.genericLinux.enable = true;

  programs.home-manager.enable = true;
}
