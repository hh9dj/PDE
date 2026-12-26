{ pkgs, ... }:
{
  home.packages = with pkgs; [
    glab
  ];
  programs = {
    gh.enable = true;
    git = {
      enable = true;
      includes = [
        { path = "~/.gitconfig-local.inc"; }
      ];
      settings = {
        user = {
          name = "khalil hadji";
        };
        merge.conflictstyle = "diff3";
        diff.colorMoved = "default";
      };
    };
    delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        navigate = true;
        syntax-theme = "Catppuccin Latte";
        side-by-side = true;
      };
    };
  };
}
