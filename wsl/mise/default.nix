{ ... }:
{
  programs.mise = {
    enable = true;
    globalConfig = builtins.fromTOML (builtins.readFile ./config.toml);
  };
}
