# Install the alacritty config to %APPDATA%/alacritty (old file backed up).
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    install-pde-config ($here | path join alacritty.toml) ($env.APPDATA | path join alacritty alacritty.toml)
}
