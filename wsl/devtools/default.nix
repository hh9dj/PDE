{ pkgs, ... }:
{
  home.packages = with pkgs; [
    nodejs
    pnpm
    uv
    lazysql
    bottom
  ];
}
