# Install the zellij config (source: common/zellij/config.kdl, shared with NixOS, shell zsh -> nu) to ~/.config/zellij (old files are backed up as *.bak-<timestamp>).
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    let dir = $nu.home-dir | path join .config zellij
    let source = $nu.temp-dir | path join "zellij-config.kdl"
    open --raw ($here | path join .. .. common zellij config.kdl)
    | str replace --regex '(?m)^default_shell "zsh"' 'default_shell "nu"'
    | save --force --raw $source
    install-pde-config $source ($dir | path join config.kdl)
    install-pde-config ($here | path join layouts) ($dir | path join layouts)
    # Old PDE file of the removed tab notification hooks.
    remove-pde-config ($dir | path join attention.nu)
}
