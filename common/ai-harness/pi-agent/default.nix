{
  inputs,
  pkgs,
  config,
  ...
}:
let
  piDir = config.programs.pi-coding-agent.configDir;
  workmux = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.workmux;
  worktrunk = pkgs.worktrunk;
in
{
  home.file = {
    "${piDir}/zentui.json".source = ./agent/zentui.json;
    "${piDir}/clipboard.json".text = builtins.toJSON {
      enabled = true;
    };
    "${piDir}/extensions/rtk.ts".source = "${pkgs.rtk.src}/hooks/pi/rtk.ts";
    "${piDir}/extensions/workmux-status.ts".source =
      "${workmux.src}/resources/pi/extensions/workmux-status.ts";

    "${piDir}/skills/merge" = {
      source = "${workmux.src}/skills/merge";
      recursive = true;
    };
    "${piDir}/skills/open-pr" = {
      source = "${workmux.src}/skills/open-pr";
      recursive = true;
    };
    "${piDir}/skills/rebase" = {
      source = "${workmux.src}/skills/rebase";
      recursive = true;
    };
    "${piDir}/skills/workmux" = {
      source = "${workmux.src}/skills/workmux";
      recursive = true;
    };
    "${piDir}/skills/worktree" = {
      source = "${workmux.src}/skills/worktree";
      recursive = true;
    };
    "${piDir}/skills/worktrunk" = {
      source = "${worktrunk.src}/skills/worktrunk";
      recursive = true;
    };
  };

  programs.pi-coding-agent = {
    enable = true;
    package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.pi;
    extraPackages = with pkgs; [
      nodejs
    ];
    settings = {
      defaultProvider = "openrouter";
      defaultModel = "deepseek/deepseek-v4.1-flash-1214";
      defaultThinkingLevel = "high";
      defaultTools = [ "+codemode" ];
      tuiMode = "fullscreen";
      packages = [
        "npm:@curio-data/pi-intelli-search"
        "npm:@narumitw/pi-tool"
        "npm:pi-context-view"
        "npm:pi-zentui"

        {
          source = "git:github.com/hh9dj/pi-agent-extensions";
          extensions = [
            "extensions/plan-mode/index.ts"
            "extensions/skeptic-agent/index.ts"
            "extensions/deepseek-tier/index.ts"
            "extensions/openrouter-usage/index.ts"
          ];
        }
      ];
      theme = "light";
      "pi-intelli-search" = {
        searchModel = {
          provider = "openrouter";
          model = "deepseek/deepseek-v4.1-flash-1214";
        };
        extractModel = {
          provider = "openrouter";
          model = "deepseek/deepseek-v4.1-flash-1214";
        };
        collateModel = {
          provider = "openrouter";
          model = "deepseek/deepseek-v4.1-flash-1214";
        };
        searchWebSearch = {
          enabled = true;
          engine = "perplexity";
          maxResults = 8;
          reasoning = "minimal";
        };
      };
    };
    keybindings = {
      "tui.select.up" = [
        "up"
        "ctrl+p"
      ];
      "tui.select.down" = [
        "down"
        "ctrl+n"
      ];
      "tui.editor.historyNext" = [
        "down"
        "ctrl+n"
      ];
      "tui.editor.historyPrevious" = [
        "up"
        "ctrl+p"
      ];
      "app.editor.external" = "ctrl+e";
      "app.session.togglePath" = [ ];
      "app.session.toggleNamedFilter" = [ ];
      "app.session.resume" = "ctrl+r";
      "app.model.cycleForward" = [ ];
      "app.model.cycleBackward" = [ ];
      "app.thinking.cycle" = "ctrl+t";
      "app.thinking.toggle" = "ctrl+shift+t";
      "tui.input.tab" = [
        "tab"
        "ctrl+y"
      ];
      "tui.input.newLine" = "shift+enter";
      "tui.altScreen.halfPageUp" = "ctrl+alt+u";
      "tui.altScreen.halfPageDown" = "ctrl+alt+d";
      "tui.altScreen.bottom" = "ctrl+g";
    };
  };
}
