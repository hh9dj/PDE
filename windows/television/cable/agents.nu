# Source of the agents channel (agents.toml): one line per agent of every live zellij session, "state | session | pane | dir".
# State files (written by zellij\attention.nu) of panes that no longer exist are deleted here.
def main [] {
    let dir = $nu.home-dir | path join .local state zellij agents
    if not ($dir | path exists) { return }
    # live terminal panes of each session. A session that fails to list has no live panes.
    let live = zellij list-sessions --short --no-formatting | complete | get stdout | lines
    | each {|session|
        let out = zellij -s $session action list-panes -j | complete
        if $out.exit_code != 0 { [] } else {
            $out.stdout | from json | where is_plugin == false and exited == false
            | each {|p| {session: $session, pane: ($p.id | into string)} }
        }
    }
    | flatten
    let order = {waiting: 0, working: 1, completed: 2}
    ls $dir | where type == file | get name
    | each {|file|
        let agent = open $file
        if ($live | any {|p| $p.session == $agent.session and $p.pane == $agent.pane }) {
            $agent
        } else {
            rm --force $file
            null
        }
    }
    | compact
    | each {|a| {rank: ($order | get -o $a.state | default 9), line: $"($a.state) | ($a.session) | ($a.pane) | ($a.dir)"} }
    | sort-by rank
    | get line
    | to text
}
