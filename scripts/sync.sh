#!/usr/bin/env bash
# Commit and push dotfile changes.
#
#   ./scripts/sync.sh          Noctalia settings and the theme files it generates
#   ./scripts/sync.sh --all    every change under config/, noctalia/, packages/, scripts/
set -euo pipefail

REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$REPO"
export GIT_TERMINAL_PROMPT=0

exec 9>"$(git rev-parse --git-dir)/dotsync.lock"
flock 9

NOCTALIA_FILES=(
    noctalia/settings.toml
    config/hypr/noctalia.lua
    config/kitty/themes/noctalia.conf
    config/alacritty/themes/noctalia.toml
    config/ghostty/themes/noctalia
    config/helix/themes/noctalia.toml
    config/starship.toml
)

if [[ ${1:-} == --all ]]; then
    paths=(config noctalia packages scripts install.sh bootstrap.sh)
    msg="dotfiles: update"
else
    paths=()
    for f in "${NOCTALIA_FILES[@]}"; do
        if [[ -e $f ]]; then paths+=("$f"); fi
    done
    msg="noctalia: update settings"
fi

git add -A -- "${paths[@]}"

if ! git diff --cached --quiet -- "${paths[@]}"; then
    # This repo may be public: never commit something that looks like a credential.
    if git diff --cached -U0 -- "${paths[@]}" |
        grep -Eiq '^\+[[:space:]]*[A-Za-z0-9_.-]*(api_?key|token|password|passwd|secret)[[:space:]]*=[[:space:]]*"[^"]+"'; then
        git reset -q -- "${paths[@]}"
        echo "sync aborted: a change looks like it contains a credential. Check 'git diff'." >&2
        exit 1
    fi
    git commit -q -m "$msg ($(date '+%F %H:%M'))" -- "${paths[@]}"
    echo "committed: $msg"
fi

# Push anything not yet on the remote (including earlier failed pushes).
if git rev-parse -q --verify '@{u}' >/dev/null; then
    if [[ $(git rev-list --count '@{u}..HEAD') -gt 0 ]]; then
        if ! git pull -q --rebase --autostash; then
            git rebase --abort 2>/dev/null || true
            echo "pull failed (offline or conflict). Commit is saved locally." >&2
            exit 1
        fi
        git push -q
        echo "pushed"
    fi
else
    echo "no upstream branch; run: git push -u origin $(git branch --show-current)" >&2
fi
