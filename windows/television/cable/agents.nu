# Script of the agents channel (agents.toml). Usage: nu -n agents.nu list | switch <STATE|session|tab|pane>
# list [filter]: one line per agent, "STATE|session|tab|pane" (STATE uppercase). Optional filter: waiting|working|completed. tv shows it through display and passes the raw line to switch.
# State files (written by zellij\attention.nu) of panes that no longer exist are deleted by list.

# Live terminal panes of each session, with their tab name. A session that fails to list has no live panes.
# Returns null when zellij cannot list sessions, so list keeps the state files it cannot check.
def live-panes [] {
    let sessions = zellij list-sessions --short --no-formatting | complete
    let no_sessions = $sessions.exit_code == 1 and ($sessions.stderr | str lowercase | str contains "no active zellij sessions")
    if $sessions.exit_code != 0 and not $no_sessions { return null }
    $sessions.stdout | lines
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
    if $live == null { return }
    let order = {waiting: 0, working: 1, completed: 2}
    ls $dir | where type == file | get name
    | each {|file|
        let agent = try { open $file } catch { null }
        if ($agent == null) or ($agent.session? == null) or ($agent.pane? == null) or ($agent.state? == null) {
            rm --force $file
            null
        } else {
            let pane = $live | where session == $agent.session and pane == $agent.pane
            if ($pane | is-empty) {
                rm --force $file
                null
            } else {
                {state: $agent.state, session: $agent.session, tab: ($pane | first | get tab), pane: $agent.pane}
            }
        }
    }
    | compact
    | where {|a| ($filter | is-empty) or ($a.state == $filter)}
    | each {|a| {rank: ($order | get -o $a.state | default 9), line: $"($a.state | str uppercase)|($a.session)|($a.tab)|($a.pane)"}}
    | sort-by rank
    | get line
    | to text
}

# target: the raw line of list ("STATE|session|tab|pane"). tv passes the raw line as one argument.
# The tab name can contain "|", so the pane is the last field.
def "main switch" [target: string] {
    let p = $target | split row '|'
    if ($p | length) < 4 { return }
    let session = $p | get 1
    let pane_id = $p | last
    if ($session | is-empty) or ($pane_id | is-empty) { return }
    let pane = $"terminal_($pane_id)"
    if ($env.ZELLIJ? | is-empty) {
        zellij attach $session
    } else if ($env.ZELLIJ_SESSION_NAME? == $session) {
        # switch-session to the current session does nothing, so focus the pane directly
        zellij action focus-pane-id $pane
    } else {
        zellij action switch-session $session --pane-id $pane
    }
}
