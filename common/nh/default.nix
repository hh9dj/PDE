{
  config,
  pkgs,
  ...
}:

let
  pdeFlake = "${config.home.homeDirectory}/PDE";
in
{

  programs.nh = {
    enable = true;
    flake = pdeFlake;
  }
  // (
    if pkgs.stdenv.hostPlatform.isDarwin then
      {
        darwinFlake = pdeFlake;
        # user-level only; on NixOS the system nh module cleans as root
        clean = {
          enable = true;
          dates = "daily";
          extraArgs = "--keep 3";
        };
      }
    else
      {
        osFlake = pdeFlake;
      }
  );
}
