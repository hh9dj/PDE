{
  # nixos-specific overrides of common zsh
  programs.zsh.shellAliases = {
    nix_switch = "sudo nixos-rebuild switch --flake ~/PDE#nixos";
    nh_switch = "nh os switch --accept-flake-config";
    nh_clean = "nh clean all --keep 3 --keep-one";
  };
}
