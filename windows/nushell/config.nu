$env.config.show_banner = false
$env.config.buffer_editor = "nvim"
$env.config.history.max_size = 5000
# Kitty keyboard protocol: better key handling in Ghostty (also across WSL). Test in Alacritty before relying on it there.
$env.config.use_kitty_protocol = true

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
    # wsl.exe writes UTF-8 instead of UTF-16 (fixes wsl --list and captured output).
    WSL_UTF8: "1"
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
    # Ctrl+f: tv smart autocomplete, the key of common/television/config.toml. tv_smart_autocomplete comes from tv.nu (autoload, loaded after this file).
    {name: tv_autocomplete_f, modifier: control, keycode: char_f, mode: [emacs vi_insert vi_normal], event: {send: executehostcommand, cmd: "tv_smart_autocomplete"}}
]
# "tv init nu" (autoload, loaded after this file) also binds Ctrl+t (smart autocomplete) and Ctrl+r (history).
# Do not bind Ctrl+r here: a later binding wins, so one here would be dead.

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

# WSL: start Ubuntu directly in the Linux home directory.
alias ubuntu = wsl -d ubuntu-26.04 --cd '~'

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
