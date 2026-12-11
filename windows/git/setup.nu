# Install the extra git config to ~/.config/git/config. ~/.gitconfig (company settings) is not touched.
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    install-pde-config ($here | path join config) ($nu.home-path | path join .config git config)
}
