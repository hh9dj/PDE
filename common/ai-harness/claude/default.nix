{
  inputs,
  pkgs,
  ...
}:
let
  workmux = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.workmux;
  worktrunk = pkgs.worktrunk;
in
{
  home.file = {
    ".claude/keybindings.json".source = ./keybindings.json;

    # recursive: link each entry, so other files in these dirs stay put
    ".claude/agents" = {
      source = ./agents;
      recursive = true;
    };

    ".claude/skills/coordinator" = {
      source = "${workmux.src}/skills/coordinator";
      recursive = true;
    };
    ".claude/skills/merge" = {
      source = "${workmux.src}/skills/merge";
      recursive = true;
    };
    ".claude/skills/open-pr" = {
      source = "${workmux.src}/skills/open-pr";
      recursive = true;
    };
    ".claude/skills/rebase" = {
      source = "${workmux.src}/skills/rebase";
      recursive = true;
    };
    ".claude/skills/workmux" = {
      source = "${workmux.src}/skills/workmux";
      recursive = true;
    };
    ".claude/skills/worktree" = {
      source = "${workmux.src}/skills/worktree";
      recursive = true;
    };
    ".claude/skills/worktrunk" = {
      source = "${worktrunk.src}/skills/worktrunk";
      recursive = true;
    };
  };

  programs.claude-code = {
    enable = true;
    settings = builtins.fromJSON (builtins.readFile ./settings.json);
    marketplaces.workmux = workmux.src;
    plugins.workmux-status = workmux.src;
  };
}
