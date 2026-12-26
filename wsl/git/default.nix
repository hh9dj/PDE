{ pkgs, ... }:
{
  home.packages = with pkgs; [
    glab
  ];
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "khalil hadji";
        email = "khalil@email.com";
      };
      merge.conflictstyle = "diff3";
      diff.colorMoved = "default";
    };
    credential = {
      "https://gitlab.com" = {
        helper = "!glab auth git-credential";
      };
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
}
