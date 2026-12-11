# Tab notification for the zellij-attention plugin (see config.kdl). Called by the gemini hooks (windows/gemini/hooks.json).
# Usage: nu -n attention.nu waiting|completed
# - Outside zellij, or when this pane has focus: does nothing.
# - Prints nothing and always exits 0: gemini parses hook output as JSON.
def main [state: string = "completed"] {
    let pane = $env.ZELLIJ_PANE_ID?
    if ($pane | is-empty) or $state not-in [waiting completed] { return }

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
