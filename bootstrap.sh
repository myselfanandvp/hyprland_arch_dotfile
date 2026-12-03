#!/usr/bin/env bash
# One-command setup on a fresh Arch install (run as your normal user):
#
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/myselfanandvp/hyprland_arch_dotfile/main/bootstrap.sh)"
#
# Options for install.sh go after a placeholder:  bash -c "$(curl ...)" _ --no-reboot
# Environment: DOTFILES_DIR, DOTFILES_BRANCH
set -euo pipefail

main() {
    local url=https://github.com/myselfanandvp/hyprland_arch_dotfile.git
    local dir=${DOTFILES_DIR:-$HOME/hyprland_arch_dotfile}
    local branch=${DOTFILES_BRANCH:-main}

    [[ $EUID -ne 0 ]] || { echo "Run as your normal user (with sudo rights), not root." >&2; exit 1; }
    command -v pacman >/dev/null || { echo "This script is for Arch Linux." >&2; exit 1; }

    if ! command -v git >/dev/null; then
        sudo pacman -Syu --needed --noconfirm git
    fi

    if [[ -d $dir/.git ]]; then
        echo "Using existing clone: $dir"
        git -C "$dir" pull --ff-only || echo "could not update; continuing with the local copy"
    else
        git clone --branch "$branch" "$url" "$dir"
    fi

    exec bash "$dir/install.sh" "$@"
}

main "$@"
