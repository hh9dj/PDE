# Install the neovim config. Source of truth: common/nvim/config (shared with NixOS, guarded for Windows).
# Target: ~/.config/nvim (needs XDG_CONFIG_HOME=~/.config). The old ~/.config/nvim is MOVED to nvim.bak-<timestamp>,
# so old and new files never mix. Plugins are cloned by lazy.nvim at the first start (needs git and network).
use ../scripts/lib.nu *

const here = path self .

def main [--dry-run] {
    $env.PDE_DRY_RUN = $dry_run
    # nvim reads $XDG_CONFIG_HOME/nvim on every system, so the config goes to ~/.config/nvim.
    # On Windows the user variable XDG_CONFIG_HOME must point to ~/.config (GUI launches and new terminals read it).
    let config = $nu.home-path | path join .config
    install-pde-config ($here | path join .. .. common nvim config) ($config | path join nvim) --replace
    ensure-user-env XDG_CONFIG_HOME $config

    # C compiler wrapper for treesitter (zig cc). config.nu sets CC to it (see windows/README.md).
    install-pde-config ($here | path join zig-cc.cmd) ($config | path join zig-cc zig-cc.cmd)
}
