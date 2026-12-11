# nushell config. Replaces the old PowerShell profile (env vars, aliases, line editing, setup commands).
# Init scripts (starship, zoxide, carapace, tv, wt, mise) are in vendor\autoload, written by "setup nushell".
# Private settings (proxy): %APPDATA%\nushell\autoload\local.nu, template: windows/nushell/local.example.nu.
$env.config.show_banner = false
$env.config.buffer_editor = "nvim"
$env.config.history.max_size = 5000

# ENV VARS
# The PDE repo must be in $HOME\PDE (or set $env.PDE_DIR before nu starts).
$env.PDE_DIR = $env.PDE_DIR? | default ($nu.home-dir | path join PDE)
let config_dir = $nu.home-dir | path join .config
load-env {
    XDG_CONFIG_HOME: $config_dir
    EDITOR: "nvim"
    VISUAL: "nvim"
    BAT_THEME: "Catppuccin Latte"
    BAT_CONFIG_PATH: ($config_dir | path join bat config)
    RIPGREP_CONFIG_PATH: ($config_dir | path join ripgrep config)
    ZELLIJ_CONFIG_DIR: ($config_dir | path join zellij)
    TELEVISION_CONFIG: ($config_dir | path join television)
}
# C compiler for treesitter parsers (zig cc through a wrapper, see the nvim section of windows/README.md)
let zig_cc = $config_dir | path join zig-cc zig-cc.cmd
if ($zig_cc | path exists) { $env.CC = $zig_cc }

# COLORS (Catppuccin Latte: hints and the main syntax colors, readable on a light background)
$env.config.color_config = $env.config.color_config | merge {
    hints: "#8c8fa1"
    shape_string: "#40a02b"
    shape_external: "#1e66f5"
    shape_internalcall: "#1e66f5"
    shape_variable: "#8839ef"
    shape_garbage: {fg: "#d20f39"}
}

# KEYS (emacs mode, same as the old PSReadLine setup). Tab opens the completion menu (default).
$env.config.keybindings ++= [
    {name: hint_accept, modifier: control, keycode: char_y, mode: [emacs vi_insert], event: {send: historyhintcomplete}}
    {name: hint_word, modifier: control, keycode: char_o, mode: [emacs vi_insert], event: {send: historyhintwordcomplete}}
    {name: hint_accept_run, modifier: control, keycode: space, mode: [emacs vi_insert], event: [{send: historyhintcomplete} {send: enter}]}
    # up and down search the history by the text before the cursor
    {name: history_prev, modifier: control, keycode: char_p, mode: [emacs vi_insert], event: {send: up}}
    {name: history_next, modifier: control, keycode: char_n, mode: [emacs vi_insert], event: {send: down}}
    {name: edit_in_editor, modifier: control, keycode: char_e, mode: [emacs vi_insert], event: {send: openeditor}}
    # Ctrl+r: fzf over the history (newest first, no duplicates)
    {
        name: fzf_history
        modifier: control
        keycode: char_r
        mode: [emacs vi_insert]
        event: {
            send: executehostcommand
            cmd: "let sel = (history | get command | reverse | uniq | str join (char nl) | fzf --scheme=history --height=40% --reverse --prompt='history> ' --query (commandline) | str trim); if ($sel | is-not-empty) { commandline edit --replace $sel }"
        }
    }
]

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
def task [] { ^$env.EDITOR ($nu.home-dir | path join task.md) }
def --env croot [] { cd (git rev-parse --show-toplevel | str trim) }
def --env dotconf [] { cd ($nu.home-dir | path join .config) }
def pbench [] { hyperfine --warmup 5 "nu -c exit" }
def pde-pull [] { git -C $env.PDE_DIR pull --ff-only }

# keep-awake [--display] [--minutes n]: block Windows sleep while the command runs (Ctrl+C stops it)
# Setting the sleep state needs a Windows API call that nu cannot make: Windows PowerShell 5.1 does it.
def keep-awake [--display, --minutes: int = 0] {
    let script = $env.PDE_DIR | path join windows scripts keep-awake.ps1
    let args = (if $display { ["-Display"] } else { [] }) ++ ["-Minutes" ($minutes | into string)]
    ^powershell -NoProfile -ExecutionPolicy Bypass -File $script ...$args
}

# PDE SETUP: setup <tool> [--dry-run] runs windows\<tool>\setup.nu from the PDE repo.
# Old config is backed up as <file>.bak-<timestamp>. setup all: every tool. setup tools: windows\install.nu (scoop and mise installs). setup list: the names.
def pde-setup-tools [] {
    glob ($env.PDE_DIR | path join windows "*" setup.nu | str replace --all '\' '/')
    | each {|file| $file | path dirname | path basename }
    | sort
}
def pde-setup-names [] { pde-setup-tools | append [all tools list] }
def setup [tool: string@pde-setup-names, --dry-run, --skip-mise] {
    let windows = $env.PDE_DIR | path join windows
    # flags of the setup scripts: only the ones each script declares
    let dry = if $dry_run { ["--dry-run"] } else { [] }
    match $tool {
        "list" => { pde-setup-names }
        "tools" => { ^$nu.current-exe -n ($windows | path join install.nu) ...(if $skip_mise { ["--skip-mise"] } else { [] }) }
        "all" => {
            for name in (pde-setup-tools) {
                print $"== setup ($name)"
                ^$nu.current-exe -n ($windows | path join $name setup.nu) ...$dry
            }
        }
        _ => { ^$nu.current-exe -n ($windows | path join $tool setup.nu) ...$dry }
    }
}
