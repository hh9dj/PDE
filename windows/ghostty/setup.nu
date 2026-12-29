# Install the Ghostty-compatible config for Noctty (old files backed up).
# Noctty reads $XDG_CONFIG_HOME/noctty/config.ghostty (~/.config/noctty/config.ghostty),
# and %LOCALAPPDATA%/noctty/config.ghostty when XDG_CONFIG_HOME is not set.
# Install to both so the config is found however Noctty is started.
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    let source = $here | path join config.ghostty
    let xdg = $env.XDG_CONFIG_HOME? | default ($nu.home-dir | path join .config)
    let dirs = [
        ($env.LOCALAPPDATA | path join noctty)
        ($xdg | path join noctty)
    ] | uniq
    for dir in $dirs {
        install-pde-config $source ($dir | path join config.ghostty)
    }
}
