#!/usr/bin/env bash
# Install the "winter" SDDM theme from https://github.com/Darkkal44/qylock
# and make SDDM the login screen. qylock's own sddm.sh is interactive, so the
# theme is copied directly.
set -euo pipefail
# shellcheck source=scripts/lib/common.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/lib/common.sh"

QYLOCK_URL=https://github.com/Darkkal44/qylock.git
# Pinned: these files run on the login screen. Change on purpose to update.
QYLOCK_REF=${QYLOCK_REF:-4bf1400a0383695fb6d3e12b28c35f996a3db9a4}
THEME=winter
THEMES_DIR=/usr/share/sddm/themes
MAIN_CONF=/etc/sddm.conf

step "Installing SDDM theme: $THEME"
if ((DRY)); then
    echo "  would: download themes/$THEME from $QYLOCK_URL at $QYLOCK_REF"
    echo "  would: copy it to $THEMES_DIR/$THEME, select it and enable sddm"
    exit 0
fi

command -v sddm >/dev/null || { echo "sddm is not installed" >&2; exit 1; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# The full repo is several hundred MB: fetch only the one theme
git -C "$tmp" init -q
git -C "$tmp" remote add origin "$QYLOCK_URL"
git -C "$tmp" sparse-checkout set "themes/$THEME"
git -C "$tmp" fetch -q --depth 1 --filter=blob:none origin "$QYLOCK_REF"
git -C "$tmp" checkout -q FETCH_HEAD
[[ -f $tmp/themes/$THEME/Main.qml ]] || { echo "theme download failed" >&2; exit 1; }

sudo mkdir -p "$THEMES_DIR" /etc/sddm.conf.d
sudo rm -rf "${THEMES_DIR:?}/$THEME"
sudo cp -r "$tmp/themes/$THEME" "$THEMES_DIR/$THEME"
sudo chmod -R a+rX "$THEMES_DIR/$THEME"
# so that the theme font is also available system-wide
sudo install -Dm644 -t /usr/share/fonts/qylock "$THEMES_DIR/$THEME"/font/*.ttf

printf '[Theme]\nCurrent=%s\n' "$THEME" | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null
# /etc/sddm.conf overrides the directory above, so fix it too if it sets a theme
if [[ -f $MAIN_CONF ]] && grep -q '^[[:space:]]*Current[[:space:]]*=' "$MAIN_CONF"; then
    sudo sed -i "s|^[[:space:]]*Current[[:space:]]*=.*|Current=$THEME|" "$MAIN_CONF"
fi

# --force replaces another display manager if one is enabled
sudo systemctl enable --force sddm.service
sudo systemctl set-default graphical.target
echo "SDDM theme '$THEME' installed"
