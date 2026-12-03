#!/usr/bin/env bash
# Post-install for a fresh Arch system. Run as your normal user (not root).
#
#   ./install.sh                 packages, links, services, auto-sync
#   ./install.sh --dry-run       show what would happen
#   ./install.sh --adopt         keep this machine's current Noctalia settings
#   ./install.sh --no-packages   skip package installation
#   ./install.sh --no-autosync   don't enable automatic git commit/push
set -euo pipefail

REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
DRY=0 PKGS=1 AUTOSYNC=1 LINK_ARGS=()

for arg in "$@"; do
    case $arg in
        --dry-run) DRY=1; LINK_ARGS+=(--dry-run) ;;
        --adopt) LINK_ARGS+=(--adopt) ;;
        --no-packages) PKGS=0 ;;
        --no-autosync) AUTOSYNC=0 ;;
        *) echo "unknown option: $arg" >&2; exit 2 ;;
    esac
done

step() { printf '\n==> %s\n' "$*"; }
run() { if ((DRY)); then echo "  would: $*"; else "$@"; fi; }

[[ $EUID -ne 0 ]] || { echo "Run as your normal user, not root." >&2; exit 1; }
command -v pacman >/dev/null || { echo "This script is for Arch Linux." >&2; exit 1; }

FAILED=()

install_packages() {
    step "Updating system"
    run sudo pacman -Syu --needed --noconfirm base-devel git

    local all=() repo=() aur=() p helper
    mapfile -t all < <(sed 's/#.*//' "$REPO/packages/packages.txt" | awk 'NF {print $1}')
    for p in "${all[@]}"; do
        if pacman -Si "$p" >/dev/null 2>&1; then repo+=("$p"); else aur+=("$p"); fi
    done

    step "Installing ${#repo[@]} official packages"
    if ((${#repo[@]})) && ! run sudo pacman -S --needed "${repo[@]}"; then
        for p in "${repo[@]}"; do
            run sudo pacman -S --needed --noconfirm "$p" || FAILED+=("$p")
        done
    fi

    ((${#aur[@]})) || return 0
    helper=$(command -v paru || command -v yay || true)
    if [[ -z $helper ]]; then
        step "Installing paru (AUR helper)"
        if ((DRY)); then
            echo "  would: build paru-bin from the AUR"
        else
            local tmp
            tmp=$(mktemp -d)
            git clone --depth 1 https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin"
            (cd "$tmp/paru-bin" && makepkg -si)
            rm -rf "$tmp"
        fi
        helper=paru
    fi

    step "Installing ${#aur[@]} AUR packages: ${aur[*]}"
    for p in "${aur[@]}"; do
        run "$helper" -S --needed "$p" || FAILED+=("$p")
    done
}

if ((PKGS)); then install_packages; fi

step "Linking dotfiles and Noctalia settings"
run mkdir -p "$HOME/Pictures/Screenshots" "$HOME/Pictures/Wallpapers"
bash "$REPO/scripts/link.sh" "${LINK_ARGS[@]}"

step "Enabling services"
for s in NetworkManager bluetooth power-profiles-daemon docker.socket; do
    run sudo systemctl enable "$s" || echo "could not enable $s"
done

if command -v fish >/dev/null && [[ ${SHELL:-} != */fish ]]; then
    step "Setting fish as the default shell"
    run chsh -s "$(command -v fish)" || echo "chsh failed; run it manually"
fi

if ((AUTOSYNC)); then
    step "Enabling Noctalia auto-sync to git"
    run bash "$REPO/scripts/autosync.sh" || echo "auto-sync not enabled; run scripts/autosync.sh after logging in"
fi

if ((${#FAILED[@]})); then
    printf '\nThese packages failed to install: %s\n' "${FAILED[*]}"
    exit 1
fi
printf '\nDone. Reboot, then start Hyprland.\n'
