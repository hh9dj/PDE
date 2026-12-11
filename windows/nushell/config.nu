# nushell config. Mirrors windows/powershell/profile.ps1 (env vars, aliases, fzf history).
# Init scripts (starship, zoxide, carapace, tv, wt, mise) are in vendor\autoload, written by setup_nushell.
# Not ported: setup_* (run them through "setup"), keep_awake, task (use pwsh).
$env.config.show_banner = false

# ENV VARS
let config_dir = $env.USERPROFILE | path join ".config"
load-env {
    XDG_CONFIG_HOME: $config_dir
    EDITOR: "nvim"
    VISUAL: "nvim"
    BAT_THEME: "Catppuccin Latte"
    BAT_CONFIG_PATH: ($config_dir | path join "bat/config")
    RIPGREP_CONFIG_PATH: ($config_dir | path join "ripgrep/config")
    ZELLIJ_CONFIG_DIR: ($config_dir | path join "zellij")
    TELEVISION_CONFIG: ($config_dir | path join "television")
}
let zig_cc = $config_dir | path join "zig-cc/zig-cc.cmd"
if ($zig_cc | path exists) { $env.CC = $zig_cc }

# ALIASES
alias gsw = git switch
alias gclean = git clean -f
alias grs = git restore
alias ga = git add
alias gaa = git add --all
alias gst = git status
alias gss = git status --short
alias gcam = git commit -a -m
alias gcmsg = git commit -m
alias gl = git pull
alias gll = git log --oneline
alias gp = git push
alias gd = git diff
alias gds = git diff --staged

alias ls = eza
alias ll = eza -l
alias la = eza -a
alias lt = eza --tree
alias lla = eza -la
alias tree = eza --tree
alias cat = bat --paging=never
alias grep = rg --color=auto
alias rgrep = rg --no-ignore --hidden
alias c = clear
alias reload = exec nu

def e [...args] { ^$env.EDITOR ...$args }
def --env croot [] { cd (git rev-parse --show-toplevel | str trim) }
def --env dotconf [] { cd ($env.USERPROFILE | path join ".config") }
def pbench [] { hyperfine --warmup 5 "nu -c exit" }
# setup [tool]: run setup_<tool> from the pwsh profile (default: all)
def setup [tool = "all"] { pwsh -NoLogo -Command $"setup_($tool)" }

# Ctrl+r: fzf over the history (newest first, no duplicates)
$env.config.keybindings ++= [{
    name: fzf_history
    modifier: control
    keycode: char_r
    mode: [emacs vi_insert]
    event: {
        send: executehostcommand
        cmd: "let sel = (history | get command | reverse | uniq | str join (char nl) | fzf --scheme=history --height=40% --reverse --prompt='history> ' --query (commandline) | str trim); if ($sel | is-not-empty) { commandline edit --replace $sel }"
    }
}]
