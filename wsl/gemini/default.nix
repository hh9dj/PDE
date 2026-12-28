{
  pkgs,
  lib,
  ...
}:
let
  applyGeminiConfig = pkgs.writeShellScriptBin "apply_gemini_config" (builtins.readFile ./apply.sh);
in
{
  home.sessionVariables = {
    CODING_AGENT = lib.mkForce "gemini";
  };

  home.packages = [
    pkgs.jq
    applyGeminiConfig
  ];
}
