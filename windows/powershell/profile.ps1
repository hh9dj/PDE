# PowerShell 7 profile. Mirrors common/zsh (env vars, aliases, line editing).
# First install: copy this file to $PROFILE once. After that, use setup_profile (see windows/README.md).
# The PDE repo must be in $HOME\PDE (or set $env:PDE_DIR before the profile loads).

# LOCAL (not in git): proxy and other private settings. Template: windows/powershell/local.example.ps1
# Copy it to local.ps1 next to this profile and edit it. Loaded first, so later steps see the proxy.
$localScript = Join-Path (Split-Path $PROFILE) "local.ps1"
if (Test-Path $localScript) { . $localScript }

# ENV VARS
# Tools that support XDG read their config from ~\.config (nvim, git, mise ...). setup_nvim sets it for the user too.
$env:XDG_CONFIG_HOME = "$env:USERPROFILE\.config"
$env:EDITOR = "nvim"
$env:VISUAL = "nvim"
$env:BAT_THEME = "Catppuccin Latte"
$env:BAT_CONFIG_PATH = "$env:USERPROFILE\.config\bat\config"
$env:RIPGREP_CONFIG_PATH = "$env:USERPROFILE\.config\ripgrep\config"
$env:ZELLIJ_CONFIG_DIR = "$env:USERPROFILE\.config\zellij"
$env:TELEVISION_CONFIG = "$env:USERPROFILE\.config\television"
# C compiler for treesitter parsers (zig cc through a wrapper, see the nvim section of windows/README.md)
$zigCc = "$env:USERPROFILE\.config\zig-cc\zig-cc.cmd"
if (Test-Path $zigCc) { $env:CC = $zigCc }
$global:PdeDir = $env:PDE_DIR ?? "$env:USERPROFILE\PDE"
# Init scripts of tv, starship, mise, wt and zoxide, written by pde_init_cache (powershell\init-cache.ps1).
# Dot-sourcing them is much faster than running "<tool> init" at each start. First start: create them.
$global:PdeInitCache = $env:PDE_INIT_CACHE ?? "$env:LOCALAPPDATA\pde\init"
if (-not (Test-Path $global:PdeInitCache)) { & "$global:PdeDir\windows\powershell\init-cache.ps1" }


# LINE EDITING (zsh: emacs keymap + autosuggestions)
Set-PSReadLineOption -EditMode Emacs
Set-PSReadLineOption -MaximumHistoryCount 5000
Set-PSReadLineOption -HistoryNoDuplicates
# Keep the cursor at the end of the line after Ctrl+p / Ctrl+n (zsh behavior).
Set-PSReadLineOption -HistorySearchCursorMovesToEnd
Set-PSReadLineOption -PredictionSource History
Set-PSReadLineOption -PredictionViewStyle InlineView
# Syntax colors (Catppuccin Latte). The defaults use DarkGray for parameters
# and operators, which is almost invisible on a light background.
Set-PSReadLineOption -Colors @{
    Command                = "`e[38;2;64;160;43m"    # green    #40a02b
    Parameter              = "`e[38;2;30;102;245m"   # blue     #1e66f5
    Default                = "`e[38;2;76;79;105m"    # text     #4c4f69
    String                 = "`e[38;2;23;146;153m"   # teal     #179299
    Variable               = "`e[38;2;136;57;239m"   # mauve    #8839ef
    Keyword                = "`e[38;2;136;57;239m"   # mauve    #8839ef
    Operator               = "`e[38;2;4;165;229m"    # sky      #04a5e5
    Number                 = "`e[38;2;254;100;11m"   # peach    #fe640b
    Member                 = "`e[38;2;114;135;253m"  # lavender #7287fd
    Type                   = "`e[38;2;223;142;29m"   # yellow   #df8e1d
    Comment                = "`e[38;2;124;127;147m"  # overlay2 #7c7f93
    Error                  = "`e[38;2;210;15;57m"    # red      #d20f39
    InlinePrediction       = "`e[38;2;140;143;161m"  # overlay1 #8c8fa1
    ListPrediction         = "`e[38;2;30;102;245m"   # blue     #1e66f5
    ListPredictionSelected = "`e[48;2;204;208;218m"  # surface0 #ccd0da
    Selection              = "`e[48;2;204;208;218m"  # surface0 #ccd0da
    ContinuationPrompt     = "`e[38;2;124;127;147m"  # overlay2 #7c7f93
}
Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
Set-PSReadLineKeyHandler -Chord Ctrl+y -Function AcceptSuggestion
Set-PSReadLineKeyHandler -Chord Ctrl+o -Function ForwardWord
Set-PSReadLineKeyHandler -Chord Ctrl+p -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Chord Ctrl+n -Function HistorySearchForward
Set-PSReadLineKeyHandler -Chord Ctrl+e -Function ViEditVisually
Set-PSReadLineKeyHandler -Chord Ctrl+Spacebar -ScriptBlock {
    [Microsoft.PowerShell.PSConsoleReadLine]::AcceptSuggestion()
    [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine()
}

# tv: Ctrl+f smart autocomplete (tv init also binds Ctrl+r, fzf rebinds it below)
$initScript = Join-Path $global:PdeInitCache "tv.ps1"
if (Test-Path $initScript) { . $initScript }

# fzf: Ctrl+r history search (file: windows/fzf/fzf.ps1, copy it next to the profile)
$fzfScript = Join-Path (Split-Path $PROFILE) "fzf.ps1"
if (Test-Path $fzfScript) { . $fzfScript }

# ALIASES
# Remove built-in aliases that collide with the names below
# (gl = Get-Location, gp = Get-ItemProperty, ls = Get-ChildItem).
foreach ($name in @("gl", "gp", "ls", "cat")) {
    Remove-Alias -Name $name -Force -ErrorAction SilentlyContinue
}

# git
function gsw { git switch @args }
function gclean { git clean -f @args }
function grs { git restore @args }
function ga { git add @args }
function gaa { git add --all @args }
function gst { git status @args }
function gss { git status --short @args }
function gcam { git commit -a -m @args }
function gcmsg { git commit -m @args }
function gl { git pull @args }
function gll { git log --oneline @args }
function gp { git push @args }
function gd { git diff @args }
function gds { git diff --staged @args }

# eza (same as Home Manager eza integration)
function ls { eza @args }
function ll { eza -l @args }
function la { eza -a @args }
function lt { eza --tree @args }
function lla { eza -la @args }
function tree { eza --tree @args }

# bat instead of cat, ripgrep for grep (rg flags, not GNU grep flags)
function cat { bat --paging=never @args }
function grep { rg --color=auto @args }
# rgrep: search everything below the current directory, also hidden and ignored files
function rgrep { rg --no-ignore --hidden @args }

# misc
function e { & $env:EDITOR @args }
function c { Clear-Host }
function .. { Set-Location .. }
function dotconf { Set-Location "$env:USERPROFILE\.config" }
function nvim_shada_clear { Remove-Item "$env:LOCALAPPDATA\nvim-data\shada\main.shada" }
function pbench { hyperfine --warmup 5 "pwsh -NoLogo -Command exit" }
function reload { . $PROFILE }
# keep_awake [-Display] [-Minutes n]: block Windows sleep while the command runs (Ctrl+C stops it)
function keep_awake { & "$global:PdeDir\windows\scripts\keep-awake.ps1" @args }
function task { & $env:EDITOR "$env:USERPROFILE\task.md" }

# go to the Git repository root
function croot {
    $root = git rev-parse --show-toplevel 2>$null
    if ($LASTEXITCODE -eq 0) {
        Set-Location $root
    }
}

# PDE SETUP (each setup_<tool> runs windows\<tool>\setup.ps1 from the PDE repo)
# Old config is backed up as <file>.bak-<timestamp>. Add -DryRun to see what would change.
$global:PdeSetupScripts = [ordered]@{
    profile    = "powershell\setup.ps1"
    nushell    = "nushell\setup.ps1"
    zellij     = "zellij\setup.ps1"
    starship   = "starship\setup.ps1"
    alacritty  = "alacritty\setup.ps1"
    git        = "git\setup.ps1"
    television = "television\setup.ps1"
    gemini     = "gemini\apply.ps1"
    bat        = "bat\setup.ps1"
    ripgrep    = "ripgrep\setup.ps1"
    mise       = "mise\setup.ps1"
    nvim       = "nvim\setup.ps1"
    glazewm    = "glazewm\setup.ps1"
    yasb       = "yasb\setup.ps1"
    worktrunk  = "worktrunk\setup.ps1"
    yazi       = "yazi\setup.ps1"
    flow       = "flow-launcher\setup.ps1"
    tools      = "install.ps1"
}
foreach ($tool in $global:PdeSetupScripts.Keys) {
    $path = Join-Path $global:PdeDir "windows\$($global:PdeSetupScripts[$tool])"
    Set-Item -Path "function:global:setup_$tool" -Value ([scriptblock]::Create("& '$path' @args"))
}
# Every tool except "tools" (scoop installs, run it once by hand: setup_tools)
function setup_all {
    foreach ($tool in $global:PdeSetupScripts.Keys | Where-Object { $_ -ne "tools" }) {
        Write-Host "== setup_$tool"
        & "setup_$tool" @args
    }
}
function setup_list { $global:PdeSetupScripts.Keys | ForEach-Object { "setup_$_" }; "setup_all" }
function pde_pull { git -C $global:PdeDir pull --ff-only }
# Write the init scripts again (after a tool upgrade, or after a change of $env:PDE_MISE_ACTIVATE)
function pde_init_cache { & "$global:PdeDir\windows\powershell\init-cache.ps1" @args }

# INTEGRATIONS (cached init scripts, only present if the tool is installed)
# - starship: prompt.
# - mise (opt-in, $env:PDE_MISE_ACTIVATE in local.ps1): puts the tools of the current directory in PATH
#   (after starship: both wrap the prompt). Without it, the shims dir in the user PATH gives the tools (setup_mise).
# - wt (worktrunk): git worktrees. The wrapper function changes the directory after wt switch.
# - zoxide: replaces cd. Last, because it wraps the prompt too.
foreach ($name in "starship", "mise", "wt", "zoxide") {
    $initScript = Join-Path $global:PdeInitCache "$name.ps1"
    if (Test-Path $initScript) { . $initScript }
}
