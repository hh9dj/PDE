{ pkgs, ... }:

let
  cache = import ../../common/cache-settings.nix;
in
{
  nix.package = pkgs.lix;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    ssl-cert-file = "/etc/ssl/certs/ca-certificates.crt";
    inherit (cache) substituters trusted-public-keys;
  };
}
