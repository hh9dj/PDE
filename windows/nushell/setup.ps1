# Install the nushell config and the init scripts of the shell integrations (old config backed up).
# config.nu goes to %APPDATA%\nushell. Each init script goes to vendor\autoload, which nu loads after config.nu
# (no "<tool> init" process at start). Run it again after a tool upgrade. A missing tool has no file and is skipped.
param([switch]$DryRun)
$ErrorActionPreference = "Stop"
. "$PSScriptRoot/../scripts/lib.ps1"

$dir = Join-Path $env:APPDATA "nushell"
Install-PdeConfig -Source "$PSScriptRoot/config.nu" -Target (Join-Path $dir "config.nu") -DryRun:$DryRun

# name -> command that prints the init script. mise is opt-in ($env:PDE_MISE_ACTIVATE), like in the pwsh profile.
$generators = [ordered]@{
    carapace = { carapace _carapace nushell }
    mise     = { if ($env:PDE_MISE_ACTIVATE) { mise activate nu } }
    starship = { starship init nu }
    tv       = { tv init nu }
    zoxide   = { zoxide init nushell --cmd cd }
    wt       = {
        # Windows Terminal also installs a wt.exe alias (WindowsApps): WORKTRUNK_BIN points the wrapper to the real binary.
        $wtExe = Get-Command wt -CommandType Application -All -ErrorAction SilentlyContinue |
            Where-Object Source -notmatch 'WindowsApps' | Select-Object -First 1
        if ($wtExe) {
            "`$env.WORKTRUNK_BIN = '$($wtExe.Source)'"
            & $wtExe.Source config shell init nu
        }
    }
}

$autoload = Join-Path $dir "vendor/autoload"
if (-not $DryRun) { New-Item -ItemType Directory -Force -Path $autoload | Out-Null }
foreach ($name in $generators.Keys) {
    $file = Join-Path $autoload "$name.nu"
    $content = if (Get-Command $name -CommandType Application -ErrorAction SilentlyContinue) {
        $out = & $generators[$name] | Out-String
        if ($LASTEXITCODE -eq 0) { $out }
    }
    if ($DryRun) {
        Write-Host "$(if ($content) { "would write $file" } else { "would skip  $name (not installed, disabled or no nu support)" })"
    } elseif ($content) {
        Set-Content -Path $file -Value $content -Encoding utf8 -NoNewline
        Write-Host "wrote       $file"
    } else {
        Remove-Item $file -ErrorAction SilentlyContinue
        Write-Host "skipped     $name (not installed, disabled or no nu support)"
    }
}
