# Merge the PDE gemini-cli settings into ~/.gemini WITHOUT replacing company config.
# - settings.json: sets only ui.theme (built-in ANSI Light theme, follows the terminal palette) and
#   general.preferredEditor (values from settings.json). All other keys stay.
#   The custom theme of older PDE versions (ui.customThemes.CatppuccinLatte) is removed; company themes stay.
#   Also adds the mcpServers of settings.json (nushell MCP server, needs nu in PATH). Other servers stay.
#   Also merges the hook groups of hooks.json (zellij tab notifications, needs "setup zellij"). Company hooks stay.
# - keybindings.json: adds the entries of keybindings.json that are missing.
# - GEMINI.md (from AGENTS.md) and skills/: copied from common/ai-harness (one folder per skill; other skills stay).
# A backup (*.bak-<timestamp>) is written before any change. Run again after a company update resets files.
# Usage: nu setup.nu [--gemini-dir <dir>] [--dry-run]
use ../scripts/lib.nu *

const here = path self .

def read-json [path: string, default: any] {
    if not ($path | path exists) { return $default }
    let raw = open --raw $path | str replace "\u{feff}" "" | str trim
    if ($raw | is-empty) { $default } else { $raw | from json }
}

# Write $data as JSON when it differs from $old (backup first).
def save-json [path: string, data: any, old: any, label: string, dry_run: bool] {
    if ($data | to json --raw) == ($old | to json --raw) { print $"($label) : unchanged"; return }
    if $dry_run { print $"($label) : would change \(dry run)"; return }
    if ($path | path exists) { cp $path $"($path).bak-(timestamp)"; remove-old-backups $path }
    mkdir ($path | path dirname)
    $data | to json --indent 2 | save --force --raw $path
    print $"($label) : updated"
}

def main [--gemini-dir: string, --dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    let gemini_dir = $gemini_dir | default ($nu.home-dir | path join .gemini)
    let shared = $here | path join .. .. common ai-harness    # AGENTS.md and skills shared with NixOS

    # settings.json: theme and editor only (values from settings.json), hooks, mcpServers
    let want = open ($here | path join settings.json)
    let settings_path = $gemini_dir | path join settings.json
    let settings = read-json $settings_path {}

    # Theme: built-in ANSI Light (uses the terminal palette, Catppuccin Latte in alacritty).
    # Drop the custom theme an older setup wrote; company themes stay.
    mut ui = $settings | get -o ui | default {}
    if "customThemes" in ($ui | columns) and ("CatppuccinLatte" in ($ui.customThemes | columns)) {
        $ui = $ui | upsert customThemes ($ui.customThemes | reject CatppuccinLatte)
    }
    let ui = $ui | upsert theme $want.ui.theme
    let general = $settings | get -o general | default {} | upsert preferredEditor $want.general.preferredEditor

    # hooks: zellij tab notifications (windows/gemini/hooks.json). Company hook groups stay.
    # Groups that call zellij\attention.nu (or the old attention.ps1) are PDE groups: they are removed, then the groups of hooks.json are added.
    let pde_hooks = open ($here | path join hooks.json)
    let is_pde = {|group| $group.hooks? | default [] | any {|hook| ($hook.command? | default "") =~ 'zellij[\\/]attention\.(nu|ps1)' } }
    mut hooks = $settings | get -o hooks | default {}
    for hook_event in ($pde_hooks | columns) {
        let kept = $hooks | get -o $hook_event | default [] | where {|group| not (do $is_pde $group) }
        $hooks = $hooks | upsert $hook_event ($kept | append ($pde_hooks | get $hook_event))
    }

    # mcpServers: add or replace the servers of settings.json by name. Company servers stay.
    let mcp = $settings | get -o mcpServers | default {} | merge $want.mcpServers

    let new = $settings | upsert ui $ui | upsert general $general | upsert hooks $hooks | upsert mcpServers $mcp
    save-json $settings_path $new $settings "settings.json (theme, preferredEditor, hooks, mcpServers)" $dry_run

    # keybindings.json: add missing entries
    let kb_path = $gemini_dir | path join keybindings.json
    let existing = read-json $kb_path []
    let wanted = open ($here | path join keybindings.json)
    let sig = {|entry| $"($entry.command? | default '')|($entry.key? | default '')" }
    # Entries an earlier version of this script added (key list instead of one key) and that are no longer wanted
    let kept = $existing | where {|entry| not ($entry.command? in [nav.dialog.down nav.dialog.up] and ($entry.keys? != null)) }
    let have = $kept | each {|entry| do $sig $entry }
    let keybindings = $kept | append ($wanted | where {|entry| (do $sig $entry) not-in $have })
    save-json $kb_path $keybindings $existing "keybindings.json" $dry_run

    # GEMINI.md and skills/ (shared with NixOS in common/ai-harness).
    install-pde-config ($shared | path join AGENTS.md) ($gemini_dir | path join GEMINI.md)
    # One folder per skill so company or other skills in ~/.gemini/skills stay put.
    # Backups go in $gemini_dir (not skills/) so gemini-cli does not load backup folders as skills.
    let stamp = timestamp
    for skill in (ls ($shared | path join skills) | where type == dir | get name) {
        let name = $skill | path basename
        let target = $gemini_dir | path join skills $name
        if (same-content $skill $target) { print $"up to date  ($target)"; continue }
        let backup = if ($target | path exists) { $gemini_dir | path join $"skill-($name).bak-($stamp)" }
        let note = if $backup == null { "" } else { " (backup: " + $backup + ")" }
        if $dry_run { print $"would copy  ($skill) -> ($target)($note)"; continue }
        if $backup != null { mv $target $backup; remove-old-backups ($gemini_dir | path join $"skill-($name)") }
        mkdir $target
        ls --all $skill | get name | each {|item| cp --recursive $item $target } | ignore
        print $"installed   ($target)($note)"
    }
}
