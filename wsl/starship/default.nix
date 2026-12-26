{
  programs.starship.settings.custom.wsl = {
    when = ''test -n "$WSL_DISTRO_NAME"'';
    shell = [ "sh" ];
    format = "[ \[WSL\] ]($style)";
    style = "bold green";
  };
}
