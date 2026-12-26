{
  pkgs,
  ...
}:

{
  imports = [
    ../common/home.nix
  ];

  home-manager.users.khalil = {
    imports = [
      ./voxtype
      ./assets
      ./cliphist
      ./fuzzel
      ./gtk
      ./hyprland
      ./noctalia
      ./pulsemixer
      ./raffi
      ./satty
      ./share-picker
      ./systemd
      ./wayscriber
      ./xdg
      ./zathura
      ./nh
      ./zsh
    ];

    home = {
      homeDirectory = "/home/khalil";
      packages = with pkgs; [
        # TODO: package : shuck / zshcs
        bluetui
        impala
        libnotify
        playerctl
        slurp
        socat
        vial
        wl-clipboard
        blanket
      ];
    };
  };
}
