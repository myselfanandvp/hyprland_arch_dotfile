#!/usr/bin/env bash
# Post-install for a fresh Arch system. Run as your normal user (not root).
#
#   ./install.sh                 packages, links, services, auto-sync
#   ./install.sh --dry-run       show what would happen
#   ./install.sh --adopt         keep this machine's current Noctalia settings
#   ./install.sh --no-packages   skip package installation
#   ./install.sh --no-autosync   don't enable automatic git commit/push
set -euo pipefail

# shellcheck source=scripts/lib/common.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/scripts/lib/common.sh"
PKGS=1 AUTOSYNC=1 LINK_ARGS=()

for arg in "$@"; do
    case $arg in
        --dry-run) DRY=1; LINK_ARGS+=(--dry-run) ;;
        --adopt) LINK_ARGS+=(--adopt) ;;
        --no-packages) PKGS=0 ;;
        --no-autosync) AUTOSYNC=0 ;;
        *) echo "unknown option: $arg" >&2; exit 2 ;;
    esac
done

[[ $EUID -ne 0 ]] || { echo "Run as your normal user, not root." >&2; exit 1; }
command -v pacman >/dev/null || { echo "This script is for Arch Linux." >&2; exit 1; }

STATUS=0
if ((PKGS)); then bash "$REPO/scripts/packages.sh" || STATUS=1; fi

step "Linking dotfiles and Noctalia settings"
run mkdir -p "$HOME/Pictures/Screenshots" "$HOME/Pictures/Wallpapers"
bash "$REPO/scripts/link.sh" "${LINK_ARGS[@]}"

bash "$REPO/scripts/services.sh"

if ((AUTOSYNC)); then
    step "Enabling Noctalia auto-sync to git"
    run bash "$REPO/scripts/autosync.sh" || echo "auto-sync not enabled; run scripts/autosync.sh after logging in"
fi

if ((STATUS)); then
    echo "Finished, but some packages failed (see above)."
else
    printf '\nDone. Reboot, then start Hyprland.\n'
fi
exit "$STATUS"
