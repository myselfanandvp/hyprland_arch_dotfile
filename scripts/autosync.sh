#!/usr/bin/env bash
# Enable (or disable) automatic commit + push when Noctalia settings change.
#   ./scripts/autosync.sh          enable
#   ./scripts/autosync.sh --off    disable
set -euo pipefail

REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
UNITS="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"

if [[ ${1:-} == --off ]]; then
    systemctl --user disable --now dotsync.path dotsync.timer
    exit 0
fi

mkdir -p "$UNITS"
cat > "$UNITS/dotsync.service" <<UNIT
[Unit]
Description=Commit and push Noctalia settings

[Service]
Type=oneshot
# wait so that a burst of GUI changes becomes one commit
ExecStartPre=/usr/bin/sleep 30
ExecStart=/usr/bin/bash "$REPO/scripts/sync.sh"
UNIT

cat > "$UNITS/dotsync.path" <<UNIT
[Unit]
Description=Watch Noctalia settings

[Path]
PathChanged=$REPO/config/settings.toml
PathChanged=$REPO/config/.config/hypr/noctalia.lua

[Install]
WantedBy=default.target
UNIT

# Safety net: catches changes made during a running sync and retries failed pushes
cat > "$UNITS/dotsync.timer" <<UNIT
[Unit]
Description=Periodic dotfile sync

[Timer]
OnStartupSec=5min
OnUnitActiveSec=15min

[Install]
WantedBy=timers.target
UNIT

systemctl --user daemon-reload
systemctl --user enable --now dotsync.path dotsync.timer
echo "auto-sync on. Logs: journalctl --user -u dotsync"
