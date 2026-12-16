# Shared helpers for the PDE setup scripts. Use: use ../scripts/lib.nu *
# A setup script sets $env.PDE_DRY_RUN in its main, so the helpers only print what they would do.

def dry-run? [] { ($env.PDE_DRY_RUN? | default false) in [true "true"] }

export def timestamp [] { date now | format date "%Y%m%d-%H%M%S" }

def file-hash [path: string] { open --raw $path | hash sha256 }

# True when every file of $source exists in $target with the same content.
export def same-content [source: string, target: string] {
    if not ($target | path exists) { return false }
    if ($source | path type) == "file" {
        return (($target | path type) == "file" and (file-hash $source) == (file-hash $target))
    }
    let root = $source | path expand
    # glob wants forward slashes
    glob $"($root | str replace --all '\' '/')/**/*" --no-dir | all {|file|
        let dest = $target | path join ($file | path expand | path relative-to $root)
        ($dest | path type) == "file" and (file-hash $file) == (file-hash $dest)
    }
}

# Keep only the newest backups (<target>.bak-<timestamp>) of a target. Default 5, or $env.PDE_KEEP_BACKUPS.
export def remove-old-backups [target: string] {
    let keep = $env.PDE_KEEP_BACKUPS? | default 5 | into int
    let dir = $target | path dirname
    let prefix = $"($target | path basename).bak-"
    if not ($dir | path exists) { return }
    ls --all $dir
    | where {|e| ($e.name | path basename) | str starts-with $prefix }
    | sort-by name --reverse
    | skip $keep
    | each {|e| rm --recursive --force $e.name; print $"removed old backup ($e.name)" }
    | ignore
}

# Copy a file or a directory from the repo to its place on this machine.
# - Same content: nothing happens (no backup noise).
# - Different content: the old target is first copied to <target>.bak-<timestamp>.
# - A directory source is overlaid on the target. Extra files in the target stay.
# - With --replace the old directory is moved to the backup, so no old file mixes with the new config.
export def install-pde-config [source: string, target: string, --replace] {
    if not ($source | path exists) { error make {msg: $"Source not found: ($source)"} }
    if (same-content $source $target) { print $"up to date  ($target)"; return }

    let backup = if ($target | path exists) { $"($target).bak-(timestamp)" }
    let note = if $backup == null { "" } else { " (backup: " + $backup + ")" }
    if (dry-run?) { print $"would copy  ($source) -> ($target)($note)"; return }

    if $backup != null {
        if $replace { mv $target $backup } else { cp --recursive $target $backup }
    }
    if ($source | path type) == "file" {
        mkdir ($target | path dirname)
        cp $source $target
    } else {
        mkdir $target
        ls --all $source | get name | each {|item| cp --recursive $item $target } | ignore
    }
    print $"installed   ($target)($note)"
    if $backup != null { remove-old-backups $target }
}

# Remove an old file installed by an earlier PDE version. Honours --dry-run.
export def remove-pde-config [target: string] {
    if not ($target | path exists) { return }
    if (dry-run?) { print $"would remove ($target)"; return }
    rm --force $target
    print $"removed     ($target)"
}

# User environment variables live in HKCU\Environment. nu has no command for them, reg.exe does.
# reg does not tell running programs about a change: programs started from Explorer (launcher, GlazeWM)
# see it after a sign-out. Terminals started from a program that already runs keep the old value too.
const env_key = 'HKCU\Environment'

# Value of a user variable (not expanded), or null.
export def get-user-env [name: string] {
    let out = reg query $env_key /v $name | complete
    if $out.exit_code != 0 { return null }
    $out.stdout | lines | parse --regex '^\s*\S+\s+REG_\w+\s+(?<value>.*)$' | get value | first
}

export def set-user-env [name: string, value: string, --expand] {
    let type = if $expand { "REG_EXPAND_SZ" } else { "REG_SZ" }
    reg add $env_key /v $name /t $type /d $value /f | ignore
}

# Set a user variable when it is missing. A different value is only reported, not changed.
export def ensure-user-env [name: string, want: string] {
    let have = get-user-env $name
    if $have == $want { print $"up to date  user variable ($name)"; return }
    if $have != null { print -e $"warning: user variable ($name) is '($have)', not '($want)'. Not changed."; return }
    if (dry-run?) { print $"would set   user variable ($name)=($want)"; return }
    set-user-env $name $want
    print $"set         user variable ($name)=($want) \(sign out and in, so programs started from Explorer see it)"
}
