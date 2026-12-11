# Self-check of lib.nu. Run: nu windows/scripts/lib-test.nu
use std/assert
use lib.nu *

def main [] {
    let tmp = mktemp --directory
    let source = $tmp | path join "source.txt"
    let target = $tmp | path join "out" "target.txt"
    "one" | save $source

    # new target: installed, no backup
    install-pde-config $source $target
    assert equal (open $target) "one"
    assert equal (ls ($tmp | path join "out") | length) 1

    # same content: nothing happens
    assert (same-content $source $target)
    install-pde-config $source $target
    assert equal (ls ($tmp | path join "out") | length) 1

    # changed content: backup of the old file
    "two" | save --force $source
    assert (not (same-content $source $target))
    install-pde-config $source $target
    assert equal (open $target) "two"
    assert equal (ls ($tmp | path join "out") | length) 2

    # directory source: overlay, extra target files stay
    let dir = $tmp | path join "dir"
    mkdir ($dir | path join "sub")
    "a" | save ($dir | path join "sub" "a.txt")
    let dest = $tmp | path join "dest"
    mkdir $dest
    "keep" | save ($dest | path join "extra.txt")
    install-pde-config $dir $dest
    assert equal (open ($dest | path join "sub" "a.txt")) "a"
    assert equal (open ($dest | path join "extra.txt")) "keep"

    # only the newest backups stay
    with-env {PDE_KEEP_BACKUPS: "1"} { remove-old-backups $target }
    assert equal (ls ($tmp | path join "out") | length) 2

    rm --recursive --force $tmp
    print "lib.nu: ok"
}
