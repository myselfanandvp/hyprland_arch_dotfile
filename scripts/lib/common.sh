# shellcheck shell=bash
# Shared helpers. Source this file; do not run it.
REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_HOME="${NOCTALIA_STATE_HOME:-${XDG_STATE_HOME:-$HOME/.local/state}}"
DRY=${DRY:-0}
export REPO CONFIG_HOME STATE_HOME DRY

step() { printf '\n==> %s\n' "$*"; }
run() { if ((DRY)); then echo "  would: $*"; else "$@"; fi; }
