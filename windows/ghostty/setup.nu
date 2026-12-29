# Install the ghostty config to %LOCALAPPDATA%/ghostty (old file backed up).
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    let dir = $env.LOCALAPPDATA | path join ghostty
    install-pde-config ($here | path join config.ghostty) ($dir | path join config.ghostty)
}
