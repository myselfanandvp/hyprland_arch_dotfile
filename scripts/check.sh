#!/usr/bin/env bash
# Syntax checks. Run before committing; tools that are not installed are skipped.
set -euo pipefail
# shellcheck source=scripts/lib/common.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/lib/common.sh"
cd "$REPO"
fail=0
have() { command -v "$1" >/dev/null || { echo "skip: $1 not installed"; return 1; }; }

if have shellcheck; then
    shellcheck -x install.sh bootstrap.sh scripts/*.sh config/hypr/scripts/*.sh || fail=1
fi
if have luac; then
    while IFS= read -r f; do luac -p "$f" || fail=1; done < <(find config/hypr -name '*.lua')
fi
if have fish; then
    for f in config/fish/{,conf.d/,functions/}*.fish; do fish -n "$f" || fail=1; done
fi
if have python3; then
    python3 -c 'import sys,tomllib; tomllib.load(open(sys.argv[1],"rb"))' noctalia/settings.toml || fail=1
fi

((fail)) && exit 1
echo "all checks passed"
