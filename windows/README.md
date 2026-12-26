# Windows PDE

Keyboard-driven developer environment on a locked-down Windows laptop. No administrator rights: nu, scoop and mise only.

## Constraints

- A company proxy and registry serve npm, pip and go. The configs never change proxy, registry or credential settings.
- gemini-cli has company policies and extensions. Only user settings are merged.
- Config goes to `~\.config` when the tool supports it.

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
- Alacritty starts nu. Run `wsl` from nu to enter the WSL setup; Alacritty 0.17 defaults to `terminal.osc52 = "OnlyCopy"`, so tmux in WSL can set the Windows clipboard (check from WSL inside tmux: `printf '\033]52;c;%s\a' "$(printf test | base64)"`).

## Commands

- `setup <tool>`: alacritty, bat, flow-launcher, gemini, git, glazewm, mise, nushell, nvim, ripgrep, starship, television, worktrunk, yasb, yazi, zellij. `--dry-run` shows the changes.
- `setup all`, `setup tools` (`install.nu`), `setup list`, `pde-pull`.
- `keep-awake [--display] [--minutes n]`: blocks Windows sleep. Run it in its own zellij pane; Ctrl+C releases it. Check with `powercfg /requests`.
- Backups: `<name>.bak-<timestamp>`, the 5 newest are kept (`$env.PDE_KEEP_BACKUPS` changes it).
- Self-check of the setup helpers: `nu windows\scripts\lib-test.nu`.

## Config locations

- `~\.config`: yazi, yasb, zellij, starship, git, television, bat, ripgrep, nvim, mise (`conf.d`), zig wrapper.
- Tool default (no XDG support or company managed): alacritty `%APPDATA%`, worktrunk `%APPDATA%`, glazewm `~\.glzr`, gemini `~\.gemini`, Flow Launcher, nu `~\.config\nushell`.

Shared with NixOS (source in `common/`): `nvim`, `yazi`, `zellij` (config), `television` (config and cable), `gemini` (instructions, skills, settings, and keybindings).
