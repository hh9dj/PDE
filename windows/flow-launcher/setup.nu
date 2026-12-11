# Apply the Flow Launcher config. Mirrors nixos/fuzzel (layout, font, colors, keys).
# Usage: nu windows/flow-launcher/setup.nu [--dry-run]
# Flow Launcher must have run once, so that Settings.json exists.
use ../scripts/lib.nu *

def main [--dry-run] {
    # Scoop installs the portable build (UserData next to the app).
    # The installer build uses %APPDATA%\FlowLauncher.
    let candidates = [
        ($nu.home-path | path join scoop persist flow-launcher UserData)
        ($env.APPDATA | path join FlowLauncher)
    ]
    let data_dir = $candidates | where {|dir| $dir | path join Settings Settings.json | path exists } | get 0?
    if $data_dir == null {
        error make {msg: $"Settings.json not found in: ($candidates | str join ', '). Start Flow Launcher once, then run this script again."}
    }
    let path = $data_dir | path join Settings Settings.json

    # Settings (only these keys change, the rest of the file is kept)
    let values = {
        # GlazeWM uses alt+space for the terminal (hyprland SUPER + D = launcher)
        Hotkey: "Alt + D"

        # fuzzel: lines=8, width=40, line-height=38, anchor=center
        MaxResultsToShow: 8
        KeepMaxResults: true
        WindowSize: 600
        WindowHeightSize: 42
        ItemHeightSize: 44

        # fuzzel: font=JetBrains Mono:size=14, use-bold=yes
        QueryBoxFont: "JetBrainsMono Nerd Font"
        QueryBoxFontWeight: "Bold"
        QueryBoxFontSize: 18
        ResultFont: "JetBrainsMono Nerd Font"
        ResultItemFontSize: 16
        ResultSubFont: "JetBrainsMono Nerd Font"
        ResultSubItemFontSize: 12

        # fuzzel: prompt="Search apps ❯  "
        ShowPlaceholder: true
        PlaceholderText: "Search apps ❯"

        # fuzzel: next=Down Control+n Control+j, prev=Up Control+p Control+k
        SelectNextItemHotkey: "Ctrl + N"
        SelectNextItemHotkey2: "Ctrl + J"
        SelectPrevItemHotkey: "Ctrl + P"
        SelectPrevItemHotkey2: "Ctrl + K"

        # No visual extras (fuzzel has none)
        UseAnimation: false
        UseDropShadowEffect: false
        UseClock: false
        UseDate: false

        StartFlowLauncherOnSystemStartup: true
    }

    let read = {|| open --raw $path | str replace "\u{feff}" "" | from json }
    let settings = do $read
    let changed = $values | columns | where {|key| ($settings | get -o $key) != ($values | get $key) }
    if ($changed | is-empty) { print $"up to date  ($path)"; return }
    if $dry_run { print $"would update ($path) \(($changed | str join ', '))"; return }

    # Flow Launcher writes Settings.json when it exits, so stop it first.
    let flow = ps --long | where name =~ '(?i)^Flow\.Launcher'
    let exe = $flow | get command | get 0? | default "" | parse --regex '^"?(?<exe>[^"]+?\.exe)' | get exe.0?
    if ($flow | is-not-empty) {
        $flow | each {|proc| kill --force $proc.pid } | ignore
        sleep 2sec
    }

    let backup = $"($path).bak-(timestamp)"
    cp $path $backup
    remove-old-backups $path
    (do $read) | merge $values | to json --indent 2 | save --force --raw $path
    print $"Applied to ($data_dir) \(backup: ($backup | path basename))."

    if $exe != null { start $exe }
}
