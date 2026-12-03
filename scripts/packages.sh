#!/usr/bin/env bash
# Install everything listed in packages/*.txt
set -euo pipefail
# shellcheck source=scripts/lib/common.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/lib/common.sh"

FAILED=()

install_packages() {
    step "Updating system"
    run sudo pacman -Syu --needed --noconfirm base-devel git

    local all=() repo=() aur=() p helper
    mapfile -t all < <(sed 's/#.*//' "$REPO"/packages/*.txt | awk 'NF {print $1}')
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

install_packages
if ((${#FAILED[@]})); then
    printf '\nThese packages failed to install: %s\n' "${FAILED[*]}"
    exit 1
fi
