{ pkgs, ... }:
{
  home.packages = with pkgs; [
    zmk-studio
  ];
}
