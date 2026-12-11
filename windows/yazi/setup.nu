# Install the yazi config (source: common/yazi/conf, shared with NixOS) to ~/.config/yazi.
# yazi reads %APPDATA%\yazi\config on Windows, so the user variable YAZI_CONFIG_HOME must point to ~/.config/yazi.
# yazi needs file(1) for MIME detection: the one from Git for Windows (scoop), set with YAZI_FILE_ONE.
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    let config = $nu.home-path | path join .config yazi
    install-pde-config ($here | path join .. .. common yazi conf) $config
    ensure-user-env YAZI_CONFIG_HOME $config

    let file = $nu.home-path | path join scoop apps git current usr bin file.exe
    if ($file | path exists) {
        ensure-user-env YAZI_FILE_ONE $file
    } else {
        print -e $"warning: file.exe of Git for Windows not found \(($file)). Install git with scoop \(install.nu), then run setup yazi again."
    }
}
