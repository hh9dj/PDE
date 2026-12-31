# WSL

## Prerequisites

- List available distros: `wsl --list --online`
- List installed distros: `wsl --list --verbose`
- Install a distro: `wsl --install -d <DistroName>`
- Set default distro: `wsl --set-default <DistroName>`
- Shut down all distros (required after editing `/etc/wsl.conf`): `wsl --shutdown`
- Ubuntu WSL2 instance, user `khalil`, home `/home/khalil`.
- Recommended `/etc/wsl.conf`:

```ini
[boot]
systemd=true

[interop]
appendWindowsPath=false

[user]
default=<user>
```

Restart WSL from Windows after editing: `wsl --shutdown`.

## Bootstrap

1. Install Lix

```bash
curl -sSf -L https://install.lix.systems/lix | sh -s -- install
```

```bash
sudo systemctl restart nix-daemon
```

Check that it is active:

```bash
nix show-config | grep experimental-features
```

3. Clone the repo into the ext4 home, not `/mnt/c`:

```bash
git clone git@github.com:hh9dj/PDE.git ~/PDE
```

4. First activation:

```bash
nix run \
  --extra-experimental-features "nix-command flakes" \
  --option ssl-cert-file /etc/ssl/certs/ca-certificates.crt \
  --option substituters "https://cache.numtide.com https://cache.nixos.org/" \
  --option trusted-public-keys "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g= cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=" \
  github:nix-community/home-manager -- switch --flake ~/PDE#khalil
```

```bash
nh home switch
```

5. Make zsh the login shell (Home Manager installs it, it does not touch `/etc/shells`):

```bash
ZSH_PATH="$HOME/.nix-profile/bin/zsh"
echo "$ZSH_PATH" | sudo tee -a /etc/shells
chsh -s "$ZSH_PATH"
```
