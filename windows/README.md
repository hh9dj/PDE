# Windows PDE

## Bootstrap

nu must exist before `install.nu` runs. Install scoop and a first nu with the built-in Windows PowerShell:

```powershell
git clone <repo-url> $HOME\PDE
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
irm get.scoop.sh | iex
scoop install git nu
nu $HOME\PDE\windows\install.nu    # scoop apps, then the mise tools (with the pinned nu)
# sign out and in (PATH). When `nu --version` shows the mise version: scoop uninstall nu
```

`install.nu` is safe to re-run (`--skip-mise` skips the mise part). A failed app is listed at the end: check the proxy, run it again.

Then the nu config, once by hand (the `setup` command is in `config.nu`). Open a new terminal (Alacritty starts nu) and run:

```nu
nu -n ~/PDE/windows/nushell/setup.nu
# new terminal:
setup all
```

Update: `pde-pull`, then `setup all`.

## Manual steps

- Proxy: copy `nushell\local.example.nu` to `~\.config\nushell\autoload\local.nu` and set the values.
- `node` must be in your global mise config (npm backend for the nvim tools).
- Sign out and in after `install.nu`: programs started from Explorer (GlazeWM, Flow Launcher) only see new user variables then.
- `setup git` sets `user.name` only. Set the work email per repo or in `~/.gitconfig`; company config is not touched.
- nvim: `setup nvim`, open a new terminal, start `nvim` once so lazy.nvim installs the plugins.
- gemini: run `setup gemini` again after a company update resets the files.
- GlazeWM: start it once, then `setup glazewm` (`--ultrawide` for the ultrawide gaps).
- Flow Launcher: start it once so `Settings.json` exists, then `setup flow-launcher`.
- Terminals: Noctty is the main terminal on Windows (Ghostty core and config syntax, Windows nushell via `command = nu`). The config lives in `windows/ghostty/config.ghostty` and `setup ghostty` installs it to `%LOCALAPPDATA%\noctty\config.ghostty`. Alacritty is the simple fallback (no shell integration or configurable font fallback). From nu, `ubuntu` starts WSL in the Linux home; `WSL_UTF8=1` makes `wsl.exe` output UTF-8.
- Fluent Search is installed by Scoop (`fluent-search`) as a desktop search alternative to Flow Launcher.

## Commands

- `setup <tool>`: alacritty, bat, flow-launcher, gemini, ghostty, git, glazewm, mise, nushell, nvim, ripgrep, starship, television, worktrunk, yasb, yazi, zellij. `--dry-run` shows the changes.
- `setup all`, `setup tools` (`install.nu`), `setup list`, `pde-pull`.
- `keep-awake [--display] [--minutes n]`: blocks Windows sleep. Run it in its own zellij pane; Ctrl+C releases it. Check with `powercfg /requests`.
- Backups: `<name>.bak-<timestamp>`, the 5 newest are kept (`$env.PDE_KEEP_BACKUPS` changes it).
- Self-check of the setup helpers: `nu windows\scripts\lib-test.nu`.
