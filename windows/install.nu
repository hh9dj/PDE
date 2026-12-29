use scripts/lib.nu *

const here = path self .

def main [--skip-mise] {
    # Scoop
    if (which scoop.cmd | is-empty) {
        powershell -NoProfile -ExecutionPolicy Bypass -Command "Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force; Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression"
        $env.PATH = $env.PATH | prepend ($nu.home-dir | path join scoop shims)
    }

    # Git is required to add buckets
    scoop.cmd install git

    # Buckets
    let exported = scoop.cmd export | from json
    let buckets = $exported | get buckets | each {|bucket| $bucket.Name? | default $bucket.name? }
    for bucket in [extras nerd-fonts] {
        if $bucket not-in $buckets { scoop.cmd bucket add $bucket }
    }
    # Noctty (Ghostty terminal core for Windows) is in a custom bucket.
    if "noctty" not-in $buckets { scoop.cmd bucket add noctty https://github.com/amanthanvi/scoop-noctty }

    # Apps
    let apps = [
        # shell and terminal (nu itself comes from mise)
        alacritty
        noctty
        JetBrainsMono-NF

        # CLI tools without a Windows build in mise (the others come from mise, see mise/config.toml)
        eza
        btop
        mise
        make

        # desktop
        glazewm
        yasb
        flow-launcher
        fluent-search
    ]

    let installed = scoop.cmd export | from json | get apps | each {|app| $app.Name? | default $app.name? }
    mut failed = []
    for app in $apps {
        if $app in $installed {
            print $"up to date  ($app)"
            continue
        }
        scoop.cmd install $app
        if $env.LAST_EXIT_CODE != 0 { $failed ++= [$app] }
    }

    # Persistent user environment variables.
    # These are needed by programs that do not start from config.nu (for example Zellij started directly by a terminal or a launcher).
    let user_env = {
        EDITOR: "nvim"
        VISUAL: "nvim"
        ZELLIJ_CONFIG_DIR: ($nu.home-dir | path join .config zellij)
    }
    for name in ($user_env | columns) {
        if (get-user-env $name) != ($user_env | get $name) { set-user-env $name ($user_env | get $name) }
    }

    # mise tools. Needs node in the global mise config (npm backend, company registry).
    # mise\setup.nu installs config.toml and the shims dir. It runs again after the install to create the new shims.
    if not $skip_mise {
        let setup_mise = $here | path join mise setup.nu
        if (which mise | is-empty) {
            print -e "warning: mise not found in this session. Open a new terminal and run install.nu again."
        } else {
            ^$nu.current-exe -n $setup_mise
            mise install
            if $env.LAST_EXIT_CODE != 0 { $failed ++= ["mise tools"] } else { ^$nu.current-exe -n $setup_mise }
        }
    }

    if ($failed | is-not-empty) {
        print -e $"warning: Not installed: ($failed | str join ', '). Check proxy access or the notes in README.md."
        exit 1
    }
    print "Done. Open a new terminal, then run: setup all"
}
