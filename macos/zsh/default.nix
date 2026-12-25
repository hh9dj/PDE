{
  # macos-specific overrides of common zsh
  programs.zsh.shellAliases = {
    nix_switch = "sudo darwin-rebuild switch --flake ~/PDE#macbook";
    nh_switch = "nh darwin switch";
    nh_clean = "nh clean all --keep 3 --keep-one";
    refresh_wifi = "networksetup -setairportpower en0 off && networksetup -setairportpower en0 on";
  };
}
