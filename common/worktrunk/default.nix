{
  config,
  ...
}:
let
  scriptsDir = "${config.home.homeDirectory}/.local/share/worktrunk/scripts";
in
{
  programs.worktrunk = {
    enable = true;
    enableZshIntegration = true;
    settings = builtins.fromTOML (builtins.readFile ./config.toml);
  };

  home.sessionPath = [ scriptsDir ];

  home.file.".local/share/worktrunk/scripts" = {
    source = ./scripts;
    recursive = true;
    executable = true;
  };
}
