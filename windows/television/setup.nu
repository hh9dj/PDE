# Install the television config and channels to ~/.config/television (config.nu sets TELEVISION_CONFIG to this directory).
# config.toml is shared with Nix (common/television). Only the common channels that work on Windows are installed.
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    let dir = $nu.home-dir | path join .config television
    let common = $here | path join .. .. common television
    install-pde-config ($common | path join config.toml) ($dir | path join config.toml)
    for channel in [git-branch git-refs git-log git-diff git-reflog nu-history] {
        install-pde-config ($common | path join cable $"($channel).toml") ($dir | path join cable $"($channel).toml")
    }
    # Windows channels last: dirs and files replace nothing from common (not installed above).
    install-pde-config ($here | path join cable) ($dir | path join cable)
    # Old PDE files of the removed agents channel.
    for file in [agents.toml agents.nu] { remove-pde-config ($dir | path join cable $file) }
    # The tv init script (the shell_integration keybindings of config.toml) is written by "setup nushell". Run it again.
}
