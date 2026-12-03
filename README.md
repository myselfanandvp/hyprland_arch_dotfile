# Hyprland + Noctalia dotfiles (Arch)

## Fresh install

```sh
sudo pacman -S --needed git
git clone https://github.com/myselfanandvp/hyprland_arch_dotfile ~/hyprland_arch_dotfile
cd ~/hyprland_arch_dotfile
./install.sh --dry-run   # preview
./install.sh
```

Keep the clone where it is: everything is symlinked to it.
On a machine that already has the Noctalia setup you want, use `./install.sh --adopt`.
Replaced files are moved to `~/.dotfiles-backup/`.

## What is linked

| Repo | System |
|---|---|
| `config/.config/*` | `~/.config/*` |
| `config/settings.toml` | `~/.local/state/noctalia/settings.toml` |

## Git tracking

Changes made in Noctalia's settings are written into the repo through the symlink.
Auto-sync commits and pushes them about 30 seconds later to the current branch.

Pushing needs non-interactive auth, once:

```sh
gh auth login && gh auth setup-git
git config --global user.name  "Your Name"
git config --global user.email "you@example.com"
```

```sh
./scripts/sync.sh              # sync Noctalia files now
./scripts/sync.sh --all        # sync all config changes
./scripts/autosync.sh --off    # disable auto-sync
journalctl --user -u dotsync   # logs
```

This repo is public: wallpaper paths and other settings you change are visible.

## Not covered

- Wallpapers and the launcher icon referenced in `settings.toml` are not in this repo.
- `brotracker` (SUPER+D) and the Helix `js-debug` adapter need manual installation.
- No display manager is installed.
