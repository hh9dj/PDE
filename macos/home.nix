{
  imports = [
    ../common/home.nix
  ];

  home-manager.users.khalil = {
    imports = [
      ./aerospace
      ./ghostty
      ./glow
      ./nh
      ./sketchybar
      ./zsh
    ];

    home = {
      homeDirectory = "/Users/khalil";
      file.".hushlogin".text = "";
    };
  };
}
