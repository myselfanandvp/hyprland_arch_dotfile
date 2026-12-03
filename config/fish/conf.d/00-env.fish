# Environment (all shells)
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx SUDO_EDITOR /usr/bin/nvim

# -g keeps PATH defined by this file; missing directories are skipped.
# Use $HOME: a quoted "~" is not expanded.
fish_add_path -g \
    $HOME/.local/bin \
    $HOME/.cargo/bin \
    $HOME/.npm-global/bin \
    $HOME/.bun/bin \
    $HOME/go/bin \
    $HOME/Applications/depot_tools
