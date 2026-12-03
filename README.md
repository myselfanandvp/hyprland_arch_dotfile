# Hyprland + Noctalia dotfiles (Arch)

## Layout

```
install.sh          entry point
config/<app>/       linked to ~/.config/<app>
noctalia/           Noctalia GUI settings
packages/NN-*.txt   package lists by category
scripts/            packages, link, services, sync, autosync, check
  lib/common.sh     shared shell helpers
config/hypr/conf/   vars, lib, monitors, input, appearance, animations, layouts
  binds/            key bindings by topic
  rules/            window, layer and workspace rules
config/fish/        conf.d/ (startup, numbered) and functions/ (one per file)
```

## Adding things

| To add | Do this |
|---|---|
| a new app's config | put it in `config/<app>/`, run `./scripts/link.sh` |
| a package | add a line to a file in `packages/` |
| a key binding | edit the matching file in `config/hypr/conf/binds/` |
| a default app or monitor name | edit `config/hypr/conf/vars.lua` |
| a floating pop-up | add a row in `config/hypr/conf/rules/windows.lua` |
| per-machine Hyprland tweaks | create `config/hypr/conf/local.lua` |

Run `./scripts/check.sh` before committing.

## Upgrading from the old layout

After pulling, run `./scripts/link.sh` and `./scripts/autosync.sh` again. Untracked files
left under `config/.config/` (for example `fish_variables`) can be moved to `config/`.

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
| `config/*` | `~/.config/*` |
| `noctalia/settings.toml` | `~/.local/state/noctalia/settings.toml` |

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
./scripts/sync.sh --all        # sync all config, package and script changes
./scripts/autosync.sh --off    # disable auto-sync
journalctl --user -u dotsync   # logs
```

This repo is public: wallpaper paths and other settings you change are visible.

## Not covered

- Wallpapers and the launcher icon referenced in `settings.toml` are not in this repo.
- `brotracker` (SUPER+D) and the Helix `js-debug` adapter need manual installation.
- No display manager is installed.
