{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # nodejs
    pnpm
    just
    uv
    jq
    lazysql
    bottom
  ];
}
