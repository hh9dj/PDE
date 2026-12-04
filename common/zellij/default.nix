{
  # Shared with Windows (windows/zellij/setup.ps1 copies config.kdl and sets the shell to pwsh).
  # shortcut: no layouts (they start pwsh) and no tv zellij-sessions channel (Ctrl a s), add them if zellij replaces tmux here.
  programs.zellij.enable = true;

  xdg.configFile."zellij/config.kdl".source = ./config.kdl;
}
