# Script of the agents channel (agents.toml). Usage: nu -n agents.nu list | switch <session|pane>
# list [filter]: one line per agent, "STATE|session|tab|pane|dir" (STATE uppercased). Optional filter: waiting|working|completed. tv shows it through display, and passes the raw line to switch.
# State files (written by zellij\attention.nu) of panes that no longer exist are deleted by list.

# Live terminal panes of each session, with their tab name. A session that fails to list has no live panes.
def live-panes [] {
    zellij list-sessions --short --no-formatting | complete | get stdout | lines
    | each {|session|
        let out = zellij -s $session action list-panes -j | complete
        if $out.exit_code != 0 { [] } else {
            $out.stdout | from json | where is_plugin == false and exited == false
            | each {|p| {session: $session, pane: ($p.id | into string), tab: $p.tab_name} }
        }
    }
    | flatten
}

def main [] { help main }

def "main list" [filter: string = ""] {
    let dir = $nu.home-dir | path join .local state zellij agents
    if not ($dir | path exists) { return }
    let live = live-panes
    let order = {waiting: 0, working: 1, completed: 2}
    ls $dir | where type == file | get name
    | each {|file|
        let agent = open $file
        let pane = $live | where session == $agent.session and pane == $agent.pane
        if ($pane | is-empty) {
            rm --force $file
            null
        } else {
            {state: $agent.state, session: $agent.session, tab: ($pane | first | get tab), pane: $agent.pane, dir: $agent.dir}
        }
    }
    | compact
    | where {|a| ($filter | is-empty) or ($a.state == $filter)}
    | each {|a| {rank: ($order | get -o $a.state | default 9), line: $"($a.state | upcase)|($a.session)|($a.tab)|($a.pane)|($a.dir)"}}
    | sort-by rank
    | get line
    | to text
}

# target: the raw line of list ("state|session|tab|pane|dir"). tv passes the raw line, not the output template.
def "main switch" [target: string] {
    let p = $target | split row '|'
    let session = $p | get 1
    let pane = $"terminal_($p | get 3)"
    if ($env.ZELLIJ? | is-empty) {
        zellij attach $session
    } else if ($env.ZELLIJ_SESSION_NAME? == $session) {
        # switch-session to the current session does nothing, so focus the pane directly
        zellij action focus-pane-id $pane
    } else {
        zellij action switch-session $session --pane-id $pane
    }
}
