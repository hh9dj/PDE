# Install the PDE mise tools file to ~/.config/mise/conf.d/pde.toml.
# conf.d is read together with the existing ~/.config/mise/config.toml, which stays untouched.
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    install-pde-config ($here | path join config.toml) ($nu.home-path | path join .config mise conf.d pde.toml)

    # Shims: small executables in one folder (<mise data>/shims), one per installed tool.
    # With the folder in the user PATH, programs that do not start from nu (editors, GUI apps, python
    # subprocesses, other terminals) find node, python and the other mise tools too.
    let data = $env.MISE_DATA_DIR? | default ($env.LOCALAPPDATA | path join mise)
    let shims = $data | path join shims
    let parts = get-user-env Path | default "" | split row ";" | where $it != ""
    if $shims in $parts {
        print $"up to date  shims dir is in the user PATH \(($shims))"
    } else if $dry_run {
        print $"would add   ($shims) to the user PATH"
    } else {
        set-user-env Path ($parts | prepend $shims | str join ";") --expand
        print $"added       ($shims) to the user PATH \(sign out and in)"
    }
    if not $dry_run and (which mise | is-not-empty) { mise reshim }
    if not $dry_run { print "Next: mise install (downloads through the company npm registry), then run setup mise again to refresh the shims" }
}
