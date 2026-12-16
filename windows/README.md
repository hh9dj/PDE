# Windows PDE

Keyboard-driven developer environment on a locked-down Windows laptop. No WSL, no administrator rights: nu, scoop and mise only.

## Constraints

- A company proxy and registry serve npm, pip and go. The configs never change proxy, registry or credential settings.
- gemini-cli has company policies and extensions. Only user settings are merged.
- Config goes to `~\.config` when the tool supports it.

## Quick start

nu must exist before `install.nu` runs. Install scoop and a first nu with the built-in Windows PowerShell, then everything else is nu:

```powershell
git clone <repo-url> $HOME\PDE
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
irm get.scoop.sh | iex
scoop install git nu
nu $HOME\PDE\windows\install.nu    # scoop apps, then the mise tools (with the pinned nu)
# sign out and in (PATH). When `nu --version` shows the mise version: scoop uninstall nu
```

Then the nu config, once by hand (the `setup` command is in `config.nu`). Open a new terminal (Alacritty starts nu) and run the rest:

```nu
nu -n ~/PDE/windows/nushell/setup.nu
# new terminal:
setup all       # all configs (old files: <name>.bak-<timestamp>, 5 kept)
```

Update: `pde-pull`, then `setup all`. List the commands: `setup list`.

## Install script

`install.nu` (run it with `setup tools`, or `nu windows\install.nu [--skip-mise]`). Safe to run again: installed apps are skipped.

- Scoop: installs scoop if missing (Windows PowerShell 5.1, built in), adds the buckets `extras` and `nerd-fonts`, installs the apps of the list in the script.
  - terminal and font: `alacritty`, `JetBrainsMono-NF`.
  - CLI without a mise build: `eza`, `btop`, `mise`, `make`.
  - desktop: `glazewm`, `yasb`, `flow-launcher`, `autohotkey`.
- mise (`mise\config.toml`): nu (pinned to a minor version), carapace, zellij, television, starship, neovim, ripgrep, fd, fzf, zoxide, bat, delta, jq, yazi, hyperfine, ast-grep, zig, deno, tree-sitter, and the nvim tools and language servers.
- User variables: `EDITOR`, `VISUAL` = nvim, `ZELLIJ_CONFIG_DIR`.
- mise: runs `mise\setup.nu`, then `mise install` (the tools of `mise\config.toml`), then `mise\setup.nu` again to create the shims. `--skip-mise` skips this part. `node` must be in your global mise config (npm backend).
- A failed app is listed at the end. Check the proxy, then run the script again.

## Commands

- `setup <tool>`: alacritty, bat, flow-launcher, gemini, git, glazewm, mise, nushell, nvim, ripgrep, starship, television, worktrunk, yasb, yazi, zellij. It runs `windows\<tool>\setup.nu`. `--dry-run` shows the changes (`setup zellij --dry-run`).
- `setup all`: all of them. `setup tools`: `install.nu`. `setup list`, `pde-pull`.
- `keep-awake [--display] [--minutes n]`: blocks Windows sleep (`scripts\keep-awake.ps1`, run by the built-in Windows PowerShell: nu cannot call the Win32 API). Run it in its own zellij pane and keep the process alive. Detaching zellij is fine. Ctrl+C releases it. Check with `powercfg /requests`. Administrator sleep policies are not bypassed.
- Backups: `<name>.bak-<timestamp>`, the 5 newest are kept (`$env.PDE_KEEP_BACKUPS` changes it).
- Shared helpers for the setup scripts: `scripts\lib.nu` (`install-pde-config`, user variables through `reg`). Self-check: `nu windows\scripts\lib-test.nu`.
- User variables are written to `HKCU\Environment` with `reg`. `reg` does not tell running programs: programs started from Explorer (launcher, GlazeWM) see a new variable after a sign-out and sign-in.

## Tools

- Shell: `nu` (config, setup commands), `starship`, `fzf`, `television`, `zoxide`.
- Terminal and multiplexer: `alacritty`, `zellij`.
- Editor and agent: `nvim`, `gemini`.
- CLI: `git` (with `delta`), `worktrunk` (git worktrees), `bat`, `eza`, `fd`, `ripgrep`, `jq`, `btop`, `yazi`.
- Runtimes: `mise` (scoop for the rest, see Install script).
- Desktop: `glazewm`, `yasb`, `flow-launcher`.
- Clipboard history: `Win+V`.

Shared with NixOS (source in `common/`): `nvim`, `zellij` (config), `gemini` (instructions and skills).

## Config locations

- `~\.config`: yazi, yasb, zellij, starship, git, television, bat, ripgrep, nvim, mise (`conf.d`), zig wrapper.
- Tool default (no XDG support or company managed): alacritty `%APPDATA%`, worktrunk `%APPDATA%`, glazewm `~\.glzr`, gemini `~\.gemini`, Flow Launcher, nu `~\.config\nushell`.

## fzf

- No shell key of its own. `Ctrl+r` in nu is the tv history picker (`tv init nu`), and fzf is its search engine.

## zoxide

No config. The init script (`zoxide init nushell --cmd cd`, in `~\.config\nushell\autoload`) makes `cd` jump to ranked directories.

## eza

No config. `config.nu` defines `ls`, `ll`, `la`, `lla`, `lt`, `tree` (they replace the nu `ls`: text output instead of a table).

## fd

No config (fd has no config path). Used by the tv `files` and `dirs` channels.

## jq, btop

No config.

## yazi

File manager. Config source: `common/yazi/conf` (shared with NixOS). GlazeWM `Alt e` opens it in alacritty.

- Dependencies: `yazi`, `git` (scoop). yazi needs `file(1)`: the `file.exe` of Git for Windows, not the scoop `file` package.
- `setup yazi`: copies `common/yazi/conf` to `~\.config\yazi` and sets the user variables `YAZI_CONFIG_HOME` (yazi reads `%APPDATA%\yazi\config` by default) and `YAZI_FILE_ONE` (`~\scoop\apps\git\current\usr\bin\file.exe`). Open a new terminal after the first run.
- Platform rule for the shared config: Linux-only entries carry `for = "linux"` (the `y` binding with `wl-copy`). On Windows `y` stays the default yank.

## ripgrep

- `setup ripgrep`: copies `ripgrep\config` to `~\.config\ripgrep\config` (`config.nu` sets `RIPGREP_CONFIG_PATH`).
- `--smart-case`, `--hidden`, `--glob=!.git/`.
- `grep` = `rg --color=auto` (ripgrep flags, not GNU grep).
- `rgrep` = `rg --no-ignore --hidden` (also ignored files).

## bat

- Needs `bat` 0.25+ (the theme `Catppuccin Latte` is built in).
- `setup bat`: copies `bat\config` to `~\.config\bat\config` (`config.nu` sets `BAT_CONFIG_PATH`).
- `cat` = `bat --paging=never`. `cat` replaces the nu `cat` (open).

## git and delta

Extra global config. The company `~/.gitconfig` is not touched and wins on conflicts.

- Dependencies: `git`, `delta` 0.20+ (scoop). The pager (`core.pager = delta`) comes from the company config.
- `setup git`: copies `git\config` to `~\.config\git\config`. Check: `git config --global --list --show-origin`.
- `user.name = khalil hadji`.
- delta: `navigate`, `side-by-side`, `light`, `syntax-theme = Catppuccin Latte`.
- `merge.conflictstyle = diff3`, `diff.colorMoved = default`.
- Not set on purpose: email, credentials, proxy, `url.*.insteadOf`, `core.sshCommand`.

## starship

Prompt. Mirrors `common/starship/default.nix`.

- `setup starship`: copies `starship\starship.toml` to `~\.config\starship.toml`.
- Palette `catppuccin_latte`. Two lines: directory, git, fill, languages and duration on the right, prompt character below.
- `command_timeout = 1000`. gcloud module off. Emoji git status symbols.
- nu: `setup nushell` writes `starship init nu` to `~\.config\nushell\autoload`.

## nushell

The shell for everything: alacritty, zellij panes, the setup commands, the gemini hooks. Mirrors `common/zsh`.

- Dependencies: `nu` (pinned to a minor version) and `carapace-bin` (completions), both from mise (`mise\config.toml`). Optional (skipped when missing): `starship`, `zoxide`, `tv`, `wt`, `mise`, `fzf`, `eza`, `bat`.
- `setup nushell`: copies `nushell\config.nu` to `~\.config\nushell` and writes the init scripts (carapace, starship, tv, zoxide, wt, mise) to `~\.config\nushell\autoload`. nu loads them after `config.nu`, so no `<tool> init` process runs at start. Run it again after a tool upgrade or a change of `$env.PDE_MISE_ACTIVATE`. A tool without nu support has no file and is skipped.
- `config.nu`: env vars (`XDG_CONFIG_HOME`, `EDITOR`/`VISUAL` = nvim, `BAT_THEME`, `BAT_CONFIG_PATH`, `RIPGREP_CONFIG_PATH`, `ZELLIJ_CONFIG_DIR`, `TELEVISION_CONFIG`, `CC` (zig wrapper, see nvim)), Catppuccin Latte colors for hints and syntax, the aliases, the keys and the setup commands.
- Keys (emacs mode): `Ctrl+y` accept the hint, `Ctrl+o` next word of the hint, `Ctrl+Space` accept and run, `Ctrl+p`/`Ctrl+n` history search by the text before the cursor, `Ctrl+e` edit the line in nvim, `Tab` completion menu. tv: `Ctrl+f` and `Ctrl+t` smart autocomplete (`Ctrl+f` is bound in `config.nu`), `Ctrl+r` history (from `tv init nu`).
- Aliases: git (`gst`, `gaa`, `gcmsg`, `gd`, ...), eza (`ls`, `ll`, `la`, `lt`, `tree`), `cat` = bat, `grep` = rg, `rgrep`, `e`, `c`, `croot`, `dotconf`, `reload`, `task`, `pbench` (startup time, hyperfine).
- Proxy (not in git): copy `nushell\local.example.nu` to `~\.config\nushell\autoload\local.nu` and set the values. nu loads that folder after `config.nu`. Programs started by `setup` and `install.nu` inherit the proxy.
- Set `$env.PDE_DIR` before nu starts if the repo is not in `$HOME\PDE`.
- nu is not bash: no `&&` (use `;`), `$env.FOO = "x"` instead of `export`, `save` instead of `>`, `(cmd)` instead of `$(cmd)`.
- Windows PowerShell 5.1 (built in) is used in two places only: the scoop install and `keep-awake`.

## alacritty

- Dependencies: `alacritty`, `nu`, font `JetBrainsMono-NF`.
- `setup alacritty`: copies `alacritty\alacritty.toml` and `alacritty\catppuccin_latte.toml` to `%APPDATA%\alacritty` (alacritty has no XDG support on Windows).
- Theme: `alacritty\catppuccin_latte.toml` is the alacritty-theme copy, the same file Home Manager imports for `programs.alacritty.theme = "catppuccin_latte"` in `common/alacritty`. alacritty has no named themes, so `alacritty.toml` imports it with `[general] import` (alacritty 0.14+). The path is relative to the config file. ANSI black is `#5c5f77` so secondary text stays readable.
- Shell `nu`. Font JetBrainsMono Nerd Font 16. Padding 180 x 90. Scrollback 10000 lines. `TERM = xterm-256color`.
- `Shift+Enter` and `Alt+Enter` send CSI-u sequences (new line in gemini).

## zellij

tmux replacement with the same prefix and keys as `common/tmux/tmux.conf`.

- Dependencies: `zellij`, `nu`, `nvim` (scrollback editor), `tv` (`Ctrl a`, `s` and `tv zellij-sessions`).
- `setup zellij`: copies `common\zellij\config.kdl` (shared with NixOS, `default_shell` becomes `nu`) and `zellij\layouts\` to `~\.config\zellij` (`config.nu` sets `ZELLIJ_CONFIG_DIR`). Check: `zellij setup --check`.
- Tab notifications: plugin [zellij-attention](https://github.com/KiryuuLight/zellij-attention) v0.3.1 (background, no pane, `load_plugins` in `config.kdl`).
  - zellij downloads it from the pinned release URL in `config.kdl` on the first start and caches it. Behind the proxy, zellij needs `HTTPS_PROXY` in its environment (set it as a user variable if zellij starts outside nu). Errors are in the zellij log.
  - `setup zellij` copies `zellij\attention.nu` to `~\.config\zellij`. The gemini hooks call it (see gemini). The tab name gets `⏳` (gemini waits for a tool approval) or `✅` (gemini is done). Focusing the pane clears it. No icon for the pane that has focus.
  - First start: accept the plugin permission prompt.
  - Agent state files: `attention.nu working|waiting|completed|remove` also writes `~\.local\state\zellij\agents\<session>__<pane>.json`. `remove` (gemini `SessionEnd`) deletes it. The `agents` channel drops files of closed panes.
  - Manual test: `zellij pipe --name "zellij-attention::waiting::<pane id>"` from another pane.
  - New plugin version: change the URL in `config.kdl`.
- Prefix `Ctrl a`, then one key. Zellij goes back to `locked` (normal typing) after the action.
  - Panes: `Ctrl h/j/k/l` focus, `|` / `_` split, `x` close, `z` fullscreen, `p` floating panes, `f` float or embed.
  - Tabs: `c` new, `h` / `l` previous / next, `1..9` go to, `,` rename, `q` close.
  - Sessions: `s` session picker (`tv zellij-sessions`, in place of the focused pane, `Enter` switches, `Esc` quits), `d` detach, `Ctrl q` quit.
  - Agents: `a` agent list (`tv agents`, in place of the focused pane, `Enter` goes to the agent's pane, `Esc` quits).
  - `Ctrl e` scrollback in nvim, `/` search, `r` resize, `m` move, `Ctrl a` literal `Ctrl a`.
- `Alt s`: scroll mode (vi keys, `q` leaves). `V` opens the scrollback in nvim (no keyboard line selection in zellij).
- Sessions from the shell:
  - New session with a name and a layout: `zellij -s <name> -n <layout>` (`-n` = `--new-session-with-layout`, a layout name from `layouts\` or a path to a `.kdl` file). Example: `zellij -s dots -n dots`.
  - Inside zellij: `zellij action switch-session <name> --layout <layout>`.
  - Existing session: `zellij attach <name>`, or `tv zellij-sessions` (Enter switches inside zellij, attaches outside).
- Layouts in `zellij\layouts\`. Each one sets its start folder with `cwd` (`~` is the home folder), so it works from any directory.
  - `dots`: `cwd "~/PDE"`. Tabs `editor` (nvim), `shell-prompt`, `coding-agent` (gemini), bar at the bottom. nvim and gemini run in `nu -e`: quitting them leaves a shell in the pane.
  - `template`: same tabs, `cwd "~"`. Copy it to `<name>.kdl` and set `cwd` for a new project.
- Defaults changed:
  - Theme `pde-latte` (`catppuccin-latte` with grey pane frames). Full pane frames (4 borders); the focused pane's frame is dark grey, the others very light grey. `session_serialization false`, `pane_viewport_serialization false` (no resurrectable sessions).
  - `default_shell "nu"`, `default_mode "locked"`, `default_layout "compact"`, `keybinds clear-defaults=true`.
  - `pane_frames false`, `simplified_ui true`, `scroll_buffer_size 100000`, `on_force_close "detach"`, no tips or release notes.

## television (tv)

- Dependencies: `tv` (scoop: `television`), `fd`, `bat`, `eza`, `zellij`, `git`.
- `setup television`: copies `common\television\config.toml`, the common git channels, `nu-history` and `television\cable\` to `~\.config\television` (`config.nu` sets `TELEVISION_CONFIG`). The `zellij-sessions` channel runs in nu (`shell = "nu"`); the common channels run in tv's default Windows shell. Check: `tv list-channels`.
- `config.toml` is shared with Nix (`common/television/default.nix` reads it and adds the Linux-only triggers): `ctrl-n`/`ctrl-j` next, `ctrl-p`/`ctrl-k` previous, `esc` quits, default channel `files`.
- Channels: `files` (fd + bat), `dirs` (fd + eza), `zellij-sessions` (live sessions, `Enter` switches or attaches, `ctrl-x` then `kill`), `agents` (gemini agents shown as `[STATUS]-[session]-[tab]`, uppercase; 4 sources: All agents, Waiting, Done, Working; `Enter` goes to the pane, needs `setup zellij`; logic in `agents.nu`, the TOML only has templates), and from `common/television/cable`: `git-branch`, `git-refs`, `git-log`, `git-diff`, `git-reflog`.
- nu: `Ctrl+f` or `Ctrl+t` smart autocomplete (`Ctrl+f` is in `config.nu`, `Ctrl+t` in `tv init nu`, written by `setup nushell`; channel from the command: `cd` gives dirs, `nvim` gives files, `git push`/`git switch`/`wt switch`/`wt remove`/`wt merge` give branches, `git checkout`/`git merge`/`git rebase`/`git reset`/`git cherry-pick`/`git revert`/`git diff` give branches then commits). `Enter` inserts the branch name or the commit hash, `Ctrl+s` switches local/all. In `git-branch`, `Ctrl+x` opens the actions (checkout, merge...). `Ctrl+r` is tv history in nu.

## mise

- Dependencies: `mise` (scoop), `node` in your global mise config (for the npm tools).
- `setup mise`: copies `mise\config.toml` to `~\.config\mise\conf.d\pde.toml` and adds the shims dir to the user PATH. `install.nu` runs it and `mise install`. By hand: `setup mise`, `mise install` (through the company npm registry), `setup mise` again to create the shims of the new tools.
- Your `~\.config\mise\config.toml` is not changed.
- `config.toml`: `lazysql` and `worktrunk` (GitHub release), and the nvim tools, language servers, formatters, and linters (mise registry, GitHub releases, and npm backend).
- nu: the shims dir in the user PATH gives the tools. Optional: set `$env.PDE_MISE_ACTIVATE = "1"` in `local.nu`, then `setup nushell`, to load `mise activate nu` (per-directory tools and env vars of `mise.toml`). It runs `mise hook-env` at each prompt, so the prompt is slower.
- Other programs (GUI apps, `cmd.exe`, python subprocesses): the shims dir (`%LOCALAPPDATA%\mise\shims`) is first in the user PATH.

## nvim

Config source: `common/nvim/config` (shared with NixOS).

- Dependencies: `nvim` 0.12+, `git`, `rg`, `fd`, `make`, `deno`, `zig`, `tree-sitter` (scoop, `install.nu`).
- Tools, language servers, formatters, and linters (`mise\config.toml`, needs `node` for npm packages):
  - tools: `deno`, `tree-sitter`, `just`.
  - language servers: `lua-language-server`, `just-lsp`, `harper-ls`, `tinymist`, `ruff`, `marksman`, `taplo`, `bash-language-server`, `dockerfile-language-server-nodejs`, `pyright`, `typescript`, `@typescript/native-preview` (`tsgo`), `@vue/language-server`, `vscode-langservers-extracted`, `yaml-language-server`, `postgres-language-server`, `biome`.
  - formatters and linters: `stylua`, `shfmt`, `yamlfmt`, `sqruff` (also the SQL language server), `gofumpt`, `kdlfmt`, `prettierd`, `clang-format`, `dockerfmt`, `eslint_d`.
  - omitted (Nix-only or require Go/Python/Rust toolchains): `nixd`, `nixfmt`, `statix`, `gopls`, `golines`, `goimports`, `asmfmt`, `beautysh`, `prettypst`, `rustfmt`.
- Every server listed in `lua/plugins/lsp-config.lua` must be installed. A missing one shows an error when you open its file type.
- Setup:

```nu
setup nvim     # config to ~\.config\nvim, zig wrapper (nvim\zig-cc.cmd) to ~\.config\zig-cc, user variable XDG_CONFIG_HOME
setup mise
mise install
nvim           # lazy.nvim installs the plugins
```

- nvim reads `$XDG_CONFIG_HOME\nvim`. Open a new terminal after the first run. The old `%LOCALAPPDATA%\nvim` is no longer read.
- `XDG_CONFIG_HOME` also moves the config of other XDG tools (for example `gh`). Undo: `[Environment]::SetEnvironmentVariable("XDG_CONFIG_HOME", $null, "User")`.
- An existing `~\.config\nvim` is moved to `nvim.bak-<timestamp>`.
- Treesitter: no MSVC on the laptop, so parsers are built with zig. `zig cc` alone fails (`unable to parse target query x86_64-pc-windows-msvc`). The wrapper `zig-cc.cmd` changes the target to `x86_64-windows-gnu`. The profile sets `$env:CC` to it. Then `:TSInstall <lang>` works.
- Languages: bash, python, typescript/javascript (`tsc` via `tsgo`), vue (`vue_ls`), html, css, json, yaml, toml, markdown, typst, just, dockerfile, kdl, lua. PowerShell: treesitter only (no language server).
- Completion: `Ctrl+Space` or `Ctrl+l`.
- Windows code (`vim.g.is_win`): no `chmod +x` keybind.

## worktrunk

Git worktree manager (`wt`). One worktree per sub-task, each in its own zellij tab. Config: `worktrunk\config.toml`.

- Dependencies: `worktrunk` (mise, GitHub release, `install.nu`), Git for Windows (scoop `git`, hooks run with its bash), git 2.43+.
- `setup worktrunk`: copies `config.toml` to `%APPDATA%\worktrunk\config.toml` (worktrunk does not read `XDG_CONFIG_HOME` on Windows).
- nu: `setup nushell` writes `wt config shell init nu` (if your worktrunk version supports nu). The `wt` function changes the directory after `wt switch`.
  - Windows Terminal also has a `wt.exe` alias (`WindowsApps`). The init script sets `$env.WORKTRUNK_BIN` to the real binary. After a worktrunk upgrade that changes its path, run `setup nushell`.
- Worktree path: `..\<repo>.<branch>` (default). Relative uv path dependencies (`../mylib`) still resolve.
- User hooks (all repositories, no approval):
  - `pre-start`: `wt step copy-ignored` copies local gitignored files (`.env`, local config). Dependency folders (`.venv`, `node_modules`), build output (`dist/`) and caches are excluded. A copied `.venv` contains absolute paths, and NTFS has no reflinks, so copies are slow.
  - `post-switch` (background): `uv sync --frozen` if `uv.lock`, `pnpm install --frozen-lockfile` or `npm install --prefer-offline` if a lockfile exists. Dependencies are rebuilt from the package caches on every switch, so a changed lockfile is picked up. Logs: `wt config state logs`.
  - `post-switch` (background): inside zellij, `zellij action rename-tab` names the current tab after the branch.

### Workflow: parallel sub-tasks, one PR

Branch model: one feature branch per PR. Each sub-task is a worktree branch based on it. Finished sub-tasks are merged into the feature branch.

Start a feature (tab 1, main checkout):

```nu
git switch main; git pull
git switch -c feat/login          # tab 1 stays on feat/login, keep it clean
```

One tab per sub-task:

- New tab `Ctrl a c`, rename it `Ctrl a ,`.
- `wt switch -c feat/login-api --base feat/login`: creates `..\<repo>.feat-login-api`, copies `.env`, installs the dependencies in the background, changes directory.
  - `-x gemini` at the end starts gemini in the worktree.
- Splits `Ctrl a |` / `Ctrl a _`: `gemini` in one pane, `nvim` in the other. If a new pane does not start in the worktree: `wt switch feat/login-api`.
- Same for the other sub-tasks. zellij-attention marks the tab of an agent that waits or finishes.
- `wt list`: all worktrees and their state. `wt switch` alone: picker.

Merge a finished sub-task (from its worktree, after review and tests):

```nu
wt merge feat/login               # squash, rebase onto feat/login, fast-forward feat/login, remove the worktree
```

- One squashed commit per sub-task. `--no-squash` keeps the commits, `--no-remove` keeps the worktree.
- A conflict with a sub-task merged before is fixed in this worktree.
- Tab 1 must have no uncommitted changes (`feat/login` is checked out there).
- Then close the tab: `Ctrl a q`.

Open the PR (tab 1):

```nu
git fetch; git rebase origin/main # wt merge never fetches or pushes
git push -u origin feat/login
gh pr create --fill               # or the link printed by git push
```

- Review fixes: a new sub-task worktree, or a commit in tab 1. After a rebase: `git push --force-with-lease`.
- After the PR is merged: `git switch main; git pull; git branch -d feat/login`. Leftover worktrees: `wt step prune`.
- Do not check out `feat/login` in a second worktree (git refuses it).
- Two dev servers at the same time need different ports (`--port`).
- Backend + library change: same branch name in both repositories. For local tests in the backend worktree: `uv pip install -e ..\mylib.feat-login-api` (temporary, the next `uv sync` restores the lock).

## gemini

- Dependencies: `gemini` (company install, checked with 0.67.0), `nu`, `nvim`.
- `setup gemini` (runs `gemini\setup.nu`, `--dry-run` works). The gemini config files live in `gemini\`: `settings.json`, `keybindings.json`, `hooks.json`. It merges into `~\.gemini` and never replaces company config:
  - `settings.json`: only `ui.theme` and `general.preferredEditor` (values from `gemini\settings.json`). The theme is the built-in `ANSI Light`: gemini paints no hex colors and uses the terminal palette, so it matches Catppuccin Latte. The custom theme of older versions (`ui.customThemes.CatppuccinLatte`) is removed, company themes stay. It also adds `mcpServers.nushell` (`nu --mcp -n`, built into nu). `-n` skips `config.nu`, so the agent gets plain nu without your aliases (`ls` = eza, `cat` = bat). The server has no sandbox and runs with your permissions: do not set `trust` for it. Other MCP servers stay.
  - `keybindings.json`: adds the missing entries of `gemini\keybindings.json`.
  - `hooks`: merges `gemini\hooks.json`. `BeforeAgent` (`working`), `AfterAgent`, `Notification` (`ToolPermission`) and `SessionEnd` (`remove`) run `nu -n ~\.config\zellij\attention.nu` for the zellij tab notifications. Needs `setup zellij`. PDE hook groups (command with `zellij\attention.nu`, or the old `attention.ps1`) are replaced, company hook groups stay.
  - `GEMINI.md` (from `AGENTS.md`) and `skills/`: copied from `common/ai-harness` (shared with NixOS). Each skill folder is installed on its own so company or other skills in `~\.gemini\skills` stay.
- Run it again after a company update resets the files.
- Keys:
  - `ctrl+y`: accept completion (the default YOLO toggle on `ctrl+y` is removed).
  - `ctrl+n` / `ctrl+p`: down / up in lists and dialogs.
  - `ctrl+e`: open the prompt in nvim, like `Ctrl+e` in nu (the default end-of-line on `ctrl+e` is removed, `End` still works).
  - Defaults kept: `ctrl+g` prompt in nvim, `shift+tab` approval modes.
- Not changed: `policies/`, `extensions/`, `.env`, auth, security, telemetry, `mcp` settings, company hooks.

## glazewm

Tiling window manager. Mirrors `nixos/hyprland` with `Alt` as the modifier (Windows reserves most `Win` keys).

- Dependencies: `glazewm`, `yasb`, `alacritty`, `yazi`, Chrome.
- Setup: start GlazeWM once, then:

```nu
setup glazewm                              # config.yaml and toggle-ultrawide.nu to ~\.glzr\glazewm
setup glazewm --ultrawide [--side-gap 1200] # left/right gaps keep windows in the middle
```

- Layout switch without setup: the YASB button `[N]`/`[U]` runs `toggle-ultrawide.nu` (through `conhost --headless`, so no console window shows). It changes the left/right gaps of the installed config (30px or 1200px) and reloads GlazeWM. `setup glazewm` resets the layout.

- Reload: `Alt Shift R`. Set Chrome as default browser in Windows Settings.
- Keys:
  - `Alt q` close, `Alt Shift r` reload, `Alt Shift p` pause.
  - `Alt Space` alacritty, `Alt b` Chrome, `Alt e` yazi, `Alt Shift e` Explorer, `Alt c` screenshot, `Alt d` Flow Launcher.
  - `Alt h/j/k/l` focus, `Alt Shift h/j/k/l` move.
  - `Alt 1..0` workspace, `Alt Shift 1..0` move to workspace.
  - `Alt f` fullscreen, `Alt Shift f` float, `Alt g` tiling direction, `Alt r` resize mode (`h/j/k/l`, `Esc` exits).
- Defaults changed:
  - Gaps: inner 10px, outer 30px. Raise `top` if windows touch the bar.
  - Workspaces 1 to 10, no scratch workspace (`Alt s` belongs to zellij).
  - `focus_follows_cursor: false`. YASB starts and stops with GlazeWM.

## yasb

Status bar. Light theme (Catppuccin Latte), integrated with GlazeWM.

- Dependencies: `yasb` (scoop: `extras/yasb`), font `JetBrainsMono-NF`, `glazewm`.
- `setup yasb`: copies `yasb\config.yaml` and `styles.css` to `~\.config\yasb`. YASB reloads them on its own. GlazeWM starts it (`yasbc start`) and stops it.
- Left: GlazeWM workspaces (focused one in blue), icon of the focused app, its state `[F]` floating or `[T]` tiling (read every second from `glazewm query focused`).
- Center: date and time (click: calendar).
- Right: layout button `[N]` normal or `[U]` ultrawide (click: switch, see glazewm), CPU, memory, keyboard layout, battery (hidden without battery, click: time remaining), volume (click: audio menu).
- The bar reserves its space (`windows_app_bar`), so windows do not overlap it.
- Errors: `yasbc log`.

## flow-launcher

- Dependencies: `flow-launcher` (scoop), font `JetBrainsMono-NF`. Start it once so `Settings.json` exists.
- `setup flow-launcher` (runs `flow-launcher\setup.nu`): stops Flow Launcher, changes only the keys below in `Settings.json` (backup first), starts it again.
- Hotkey `Alt d`. Next / previous: `Ctrl n` / `Ctrl j`, `Ctrl p` / `Ctrl k`. Start with Windows.
- Default theme. 8 results, 600px wide, JetBrainsMono Nerd Font, no animation, shadow, clock or date.
