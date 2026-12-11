# Install the nushell config and the init scripts of the shell integrations (old config backed up).
# config.nu goes to ~/.config/nushell. Each init script goes to ~/.config/nushell/autoload, which nu loads after config.nu
# (no "<tool> init" process at start). Run it again after a tool upgrade. A missing tool has no file and is skipped.
use ../scripts/lib.nu *

const here = path self .

# stdout of a command, an error when it fails. Arguments are a list: "--cmd" after a custom command name would be read as its flag.
def capture [exe: string, args: list<string>] {
    let out = ^$exe ...$args | complete
    if $out.exit_code != 0 { error make {msg: $"($exe) ($args | str join ' ') failed: ($out.stderr | str trim)"} }
    $out.stdout
}

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    let dir = $nu.home-dir | path join .config nushell
    install-pde-config ($here | path join config.nu) ($dir | path join config.nu)

    # name -> closure that returns the init script. mise is opt-in ($env.PDE_MISE_ACTIVATE), like before.
    let generators = {
        carapace: {|| capture carapace ["_carapace" "nushell"] }
        mise: {|| if ($env.PDE_MISE_ACTIVATE? | is-not-empty) { capture mise ["activate" "nu"] } }
        starship: {|| capture starship ["init" "nu"] }
        tv: {|| capture tv ["init" "nu"] }
        zoxide: {|| capture zoxide ["init" "nushell" "--cmd" "cd"] }
        wt: {||
            # Windows Terminal also installs a wt.exe alias (WindowsApps): WORKTRUNK_BIN points the wrapper to the real binary.
            let exe = which wt --all | where type == external and path !~ WindowsApps | get 0?.path?
            if $exe != null { $"$env.WORKTRUNK_BIN = '($exe)'\n" + (capture $exe ["config" "shell" "init" "nu"]) }
        }
    }

    let autoload = $dir | path join autoload
    if not $dry_run { mkdir $autoload }
    for name in ($generators | columns) {
        let file = $autoload | path join $"($name).nu"
        let content = if (which $name | is-not-empty) {
            try { do ($generators | get $name) } catch {|err| print -e $"warning: ($name): ($err.msg)"; null }
        }
        if $dry_run {
            print (if ($content | is-not-empty) { $"would write ($file)" } else { $"would skip  ($name) \(not installed, disabled or no nu support)" })
        } else if ($content | is-not-empty) {
            $content | save --force --raw $file
            print $"wrote       ($file)"
        } else {
            rm --force $file
            print $"skipped     ($name) \(not installed, disabled or no nu support)"
        }
    }
}
