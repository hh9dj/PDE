{
  pkgs,
  inputs,
  ...
}:
{
  home.packages = [
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.workmux
  ];

  xdg.configFile."workmux/config.yaml".source = ./config.yaml;
}
