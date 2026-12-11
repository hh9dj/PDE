# Install the YASB config to ~/.config/yasb (old files backed up). YASB reloads both files on its own.
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    let dir = $nu.home-path | path join .config yasb
    install-pde-config ($here | path join config.yaml) ($dir | path join config.yaml)
    install-pde-config ($here | path join styles.css) ($dir | path join styles.css)
}
