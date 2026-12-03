#!/usr/bin/env bash
# Enable system services and set the login shell
set -euo pipefail
# shellcheck source=scripts/lib/common.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/lib/common.sh"

step "Enabling services"
for s in NetworkManager bluetooth power-profiles-daemon docker.socket; do
    run sudo systemctl enable "$s" || echo "could not enable $s"
done

if command -v fish >/dev/null && [[ ${SHELL:-} != */fish ]]; then
    step "Setting fish as the default shell"
    run sudo chsh -s "$(command -v fish)" "$(id -un)" || echo "chsh failed; run it manually"
fi
