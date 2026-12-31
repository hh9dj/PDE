{
  # Shared Nix binary cache settings for NixOS and nix-darwin hosts.
  # WSL uses the same values through wsl/cache/default.nix.
  nix.settings =
    let
      cache = import ./cache-settings.nix;
    in
    {
      inherit (cache) substituters trusted-public-keys;
    };
}
