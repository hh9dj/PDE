# Install the starship config to ~/.config/starship.toml (old file backed up).
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    install-pde-config ($here | path join starship.toml) ($nu.home-path | path join .config starship.toml)
}
