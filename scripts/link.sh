#!/usr/bin/env bash
# Symlink the dotfiles in this repo into $HOME.
#
#   ./scripts/link.sh             repo wins: existing files are backed up, then linked
#   ./scripts/link.sh --adopt     keep THIS machine's Noctalia settings: copy them
#                                 into the repo first, then link
#   ./scripts/link.sh --dry-run   only print what would happen
set -euo pipefail

REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_HOME="${NOCTALIA_STATE_HOME:-${XDG_STATE_HOME:-$HOME/.local/state}}"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)-$$"
DRY=0 ADOPT=0

for arg in "$@"; do
    case $arg in
        --dry-run) DRY=1 ;;
        --adopt) ADOPT=1 ;;
        *) echo "unknown option: $arg" >&2; exit 2 ;;
    esac
done

run() { if ((DRY)); then echo "  would: $*"; else "$@"; fi; }

link() {
    local src=$1 dst=$2
    if [[ -L $dst && "$(readlink -f -- "$dst")" == "$(readlink -f -- "$src")" ]]; then
        echo "ok      $dst"
        return
    fi
    if [[ -e $dst || -L $dst ]]; then
        local saved="$BACKUP/${dst#"$HOME"/}"
        echo "backup  $dst -> $saved"
        run mkdir -p "$(dirname -- "$saved")"
        run mv -- "$dst" "$saved"
    fi
    echo "link    $dst -> $src"
    run mkdir -p "$(dirname -- "$dst")"
    run ln -s -- "$src" "$dst"
}

# Everything in config/.config (folders and single files) goes to ~/.config
shopt -s nullglob dotglob
for src in "$REPO"/config/.config/*; do
    link "$src" "$CONFIG_HOME/$(basename -- "$src")"
done

# Noctalia GUI settings. Noctalia writes through the symlink into the repo.
LIVE="$STATE_HOME/noctalia/settings.toml"
TRACKED="$REPO/config/settings.toml"
if ((ADOPT)) && [[ -f $LIVE && ! -L $LIVE ]]; then
    echo "adopt   $LIVE -> $TRACKED"
    run cp -- "$LIVE" "$TRACKED"
fi
link "$TRACKED" "$LIVE"

run chmod +x "$CONFIG_HOME"/hypr/scripts/*.sh

if grep -q '/home/anand/' "$TRACKED" && [[ $HOME != /home/anand ]]; then
    echo "WARNING: settings.toml has /home/anand/ paths (wallpaper, launcher icon). Re-pick them in Noctalia."
fi
