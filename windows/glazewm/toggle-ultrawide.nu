# Switch the installed GlazeWM config between normal and ultrawide layout, then reload GlazeWM.
# Ultrawide: big left and right outer gaps, so the windows stay in the middle of the screen.
# Installed by "setup glazewm" to ~/.glzr/glazewm. The YASB layout button ([N]/[U]) runs it.
def main [--side-gap: int = 1200] {
    let config = $nu.home-path | path join .glzr glazewm config.yaml
    let text = open --raw $config
    # Only the outer_gap block has left: and right: keys.
    let gap = if ($text =~ r#'(?m)^\s+left: '30px''#) { $"($side_gap)px" } else { "30px" }
    $text
    | str replace --all --regex r#'(?m)^(\s+(?:left|right): )'\d+px''# $"${1}'($gap)'"
    | save --force --raw $config
    glazewm command wm-reload-config
}
