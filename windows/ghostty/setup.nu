# Install the Ghostty-compatible config to %LOCALAPPDATA%/noctty (old file backed up).
# Noctty (Windows terminal built on Ghostty's core) reads config.ghostty from there.
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    let dir = $env.LOCALAPPDATA | path join noctty
    install-pde-config ($here | path join config.ghostty) ($dir | path join config.ghostty)
}
