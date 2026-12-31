{
  # Shared Nix binary cache settings for NixOS and nix-darwin hosts.
  # WSL is not managed by a NixOS module; apply the same values in its
  # nix.conf (see wsl/README.md).
  nix.settings = {
    substituters = [
      "https://cache.numtide.com"
      "https://cache.nixos.org/"
    ];
    trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
    ];
  };
}
