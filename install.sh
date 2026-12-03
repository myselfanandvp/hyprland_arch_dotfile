#!/usr/bin/env bash
# Unattended post-install for a fresh Arch system. Run as your normal user (not root).
# Asks for the sudo password once, then installs everything and reboots.
#
#   ./install.sh                 packages, links, SDDM theme, services, auto-sync, reboot
#   ./install.sh --dry-run       show what would happen
#   ./install.sh --adopt         keep this machine's current Noctalia settings
#   ./install.sh --no-packages   skip package installation
#   ./install.sh --no-sddm       don't touch the login screen
#   ./install.sh --no-autosync   don't enable automatic git commit/push
#   ./install.sh --no-reboot     don't restart at the end
set -euo pipefail

# shellcheck source=scripts/lib/common.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/scripts/lib/common.sh"
PKGS=1 SDDM=1 AUTOSYNC=1 REBOOT=1 LINK_ARGS=()

for arg in "$@"; do
    case $arg in
        --dry-run) DRY=1; LINK_ARGS+=(--dry-run) ;;
        --adopt) LINK_ARGS+=(--adopt) ;;
        --no-packages) PKGS=0 ;;
        --no-sddm) SDDM=0 ;;
        --no-autosync) AUTOSYNC=0 ;;
        --no-reboot) REBOOT=0 ;;
        *) echo "unknown option: $arg" >&2; exit 2 ;;
    esac
done

[[ $EUID -ne 0 ]] || { echo "Run as your normal user, not root." >&2; exit 1; }
command -v pacman >/dev/null || { echo "This script is for Arch Linux." >&2; exit 1; }

# Ask for the password once and keep sudo alive for the whole run
if ! ((DRY)); then
    sudo -v
    while sleep 50; do sudo -n -v 2>/dev/null || true; done &
    KEEPALIVE=$!
    trap 'kill "$KEEPALIVE" 2>/dev/null || true' EXIT
fi

STATUS=0
if ((PKGS)); then bash "$REPO/scripts/packages.sh" || STATUS=1; fi

# Without these there is no usable desktop: stop here, and do not reboot
if ! ((DRY)); then
    for p in hyprland kitty noctalia; do
        pacman -Q "$p" >/dev/null 2>&1 || { echo "Required package missing: $p. Fix it and re-run." >&2; exit 1; }
    done
fi

step "Linking dotfiles and Noctalia settings"
run mkdir -p "$HOME/Pictures/Screenshots" "$HOME/Pictures/Wallpapers"
bash "$REPO/scripts/link.sh" "${LINK_ARGS[@]}"

bash "$REPO/scripts/services.sh"

if ((SDDM)); then
    bash "$REPO/scripts/sddm.sh" || { echo "SDDM theme setup failed. Re-run: ./scripts/sddm.sh" >&2; STATUS=1; REBOOT=0; }
fi

if ((AUTOSYNC)); then
    step "Enabling Noctalia auto-sync to git"
    run bash "$REPO/scripts/autosync.sh" || echo "auto-sync not enabled; run scripts/autosync.sh after logging in"
fi

echo
if ((STATUS)); then
    echo "Finished with errors (see above). Failed packages, if any: ~/dotfiles-failed-packages.txt"
else
    echo "Done."
fi
echo "To let auto-sync push, run once after login: gh auth login && gh auth setup-git"

if ((REBOOT)); then
    step "Rebooting in 15 seconds (Ctrl+C to cancel)"
    run sleep 15
    run sudo systemctl reboot
fi
exit "$STATUS"
