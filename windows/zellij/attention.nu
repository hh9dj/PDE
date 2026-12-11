# Tab notification for the zellij-attention plugin (see config.kdl). Called by the gemini hooks (windows/gemini/hooks.json).
# Usage: nu -n attention.nu waiting|completed|working|remove
# - Every state except remove writes the agent state file of the agent list (windows/television/cable/agents.toml). remove deletes it.
# - Tab icon: waiting and completed only. Outside zellij, or when this pane has focus: no icon.
# - Prints nothing and always exits 0: gemini parses hook output as JSON.
def main [state: string = "completed"] {
    let pane = $env.ZELLIJ_PANE_ID?
    if ($pane | is-empty) or $state not-in [waiting completed working remove] { return }

    try { write-agent-state $state $pane }
    if $state in [working remove] { return }

    try {
        # The plugin clears an icon only on a focus change, so skip the pane that has focus.
        # list-clients prints: CLIENT_ID ZELLIJ_PANE_ID RUNNING_COMMAND
        let focused = zellij action list-clients | complete | get stdout | lines | skip 1
        | each {|line| $line | split row --regex '\s+' | get 1 }
        if $"terminal_($pane)" in $focused { return }

        # Empty stdin: without a payload zellij pipe reads stdin.
        "" | zellij pipe --name $"zellij-attention::($state)::($pane)" | complete | ignore
    }
}

# Agent state file: <session>__<pane>.json in ~\.local\state\zellij\agents. One file per pane. The agent list drops the files of closed panes.
def write-agent-state [state: string, pane: string] {
    let session = $env.ZELLIJ_SESSION_NAME? | default ""
    let dir = $nu.home-dir | path join .local state zellij agents
    let file = $dir | path join $"($session)__($pane).json"
    if $state == "remove" { rm --force $file; return }
    mkdir $dir
    {session: $session, pane: $pane, state: $state, updated: (date now | into string), dir: $env.PWD} | to json | save --force $file
}
