{
  imports = [ ../../common/zsh ];

  programs.zsh.shellAliases = {
    # No nixos-rebuild on Ubuntu; the nh module sets NH_HOME_FLAKE.
    nix_switch = "nh home switch";
    nh_switch = "nh home switch";
    # `nh clean all` needs root outside NixOS.
    nh_clean = "nh clean all --keep 3 --keep-one";
  };
}
