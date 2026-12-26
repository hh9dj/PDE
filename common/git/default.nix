{
  programs = {
    gh.enable = true;
    git = {
      enable = true;
      settings = {
        user = {
          name = "khalil hadji";
          email = "h-adji_tech@proton.me";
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
