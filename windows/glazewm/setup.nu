# Install the GlazeWM config to ~/.glzr/glazewm (old file backed up). Reload GlazeWM afterwards.
# --ultrawide: big left and right gaps, so the windows stay in the middle of the screen.
# --side-gap: the left and right gap in pixels for --ultrawide (default 1200, for a 3440 px wide screen).
# Also installs toggle-ultrawide.nu (YASB layout button: switches the layout without setup).
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run, --ultrawide, --side-gap: int = 1200] {
    $env.PDE_DRY_RUN = $dry_run
    mut source = $here | path join config.yaml
    if $ultrawide {
        let patched = $nu.temp-dir | path join "glazewm-config.yaml"
        open --raw $source
        | str replace --all --regex r#'(?m)^(\s+(?:left|right): )'30px''# $"${1}'($side_gap)px'"
        | save --force --raw $patched
        $source = $patched
    }
    let dir = $nu.home-dir | path join .glzr glazewm
    install-pde-config $source ($dir | path join config.yaml)
    install-pde-config ($here | path join toggle-ultrawide.nu) ($dir | path join toggle-ultrawide.nu)
}
