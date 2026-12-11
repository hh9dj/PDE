# Install the ripgrep config to ~/.config/ripgrep/config (config.nu sets RIPGREP_CONFIG_PATH to it).
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    install-pde-config ($here | path join config) ($nu.home-path | path join .config ripgrep config)
}
