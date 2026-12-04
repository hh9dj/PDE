# Install the zellij config (source: common/zellij/config.kdl, shared with NixOS, shell zsh -> pwsh) to ~/.config/zellij (old files are backed up as *.bak-<timestamp>).
param([switch]$DryRun)
$ErrorActionPreference = "Stop"
. "$PSScriptRoot/../scripts/lib.ps1"

$dir = Join-Path $HOME ".config/zellij"
$text = (Get-Content -Raw "$PSScriptRoot/../../common/zellij/config.kdl") -replace '(?m)^default_shell "zsh"', 'default_shell "pwsh"'
$source = Join-Path ([IO.Path]::GetTempPath()) "zellij-config.kdl"
Set-Content -Path $source -Value $text -NoNewline -Encoding utf8NoBOM
Install-PdeConfig -Source $source -Target "$dir/config.kdl" -DryRun:$DryRun
Install-PdeConfig -Source "$PSScriptRoot/layouts" -Target "$dir/layouts" -DryRun:$DryRun
Install-PdeConfig -Source "$PSScriptRoot/attention.ps1" -Target "$dir/attention.ps1" -DryRun:$DryRun
