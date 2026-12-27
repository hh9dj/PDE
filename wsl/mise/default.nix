{
  config,
  ...
}:
{
  programs.mise = {
    enable = true;
    globalConfig = fromTOML (builtins.readFile ./config.toml);
  };

  home.sessionPath = [ "${config.home.homeDirectory}/.local/share/mise/shims" ];
}
