{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # nodejs
    pnpm
    uv
    jq
    lazysql
    bottom
  ];
}
