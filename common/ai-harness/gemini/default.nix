{ inputs, pkgs, ... }:
{
  home = {
    packages = [
      inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.gemini-cli
    ];

    file = {
      ".gemini/settings.json".source = ./settings.json;
      ".gemini/keybindings.json".source = ./keybindings.json;
    };
  };
}
