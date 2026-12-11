# Install the alacritty config to %APPDATA%/alacritty (old file backed up).
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    let dir = $env.APPDATA | path join alacritty
    install-pde-config ($here | path join alacritty.toml) ($dir | path join alacritty.toml)
    # alacritty has no named themes: alacritty.toml imports this theme file
    install-pde-config ($here | path join catppuccin_latte.toml) ($dir | path join catppuccin_latte.toml)
}
