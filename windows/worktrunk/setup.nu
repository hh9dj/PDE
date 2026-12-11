# Install the worktrunk user config to %APPDATA%\worktrunk\config.toml (worktrunk does not read XDG_CONFIG_HOME on Windows).
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    install-pde-config ($here | path join config.toml) ($env.APPDATA | path join worktrunk config.toml)
}
