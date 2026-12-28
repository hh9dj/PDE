{
  programs.tmux = {
    enable = true;
    tmuxp.enable = true;
  };

  xdg.configFile = {
    "tmux/tmux.conf".source = ./tmux.conf;

    "tmux/scripts/md_preview" = {
      source = ./scripts/md_preview;
      executable = true;
    };
    "tmux/scripts/scrollback_edit" = {
      source = ./scripts/scrollback_edit;
      executable = true;
    };
    "tmux/scripts/floating-pane" = {
      source = ./scripts/floating-pane;
      executable = true;
    };
    "tmux/scripts/direnv_prewarm" = {
      source = ./scripts/direnv_prewarm;
      executable = true;
    };
  };

  xdg.configFile."tmuxp" = {
    source = ./sessions;
    recursive = true;
  };

}
