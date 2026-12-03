# ~/.config/fish/config.fish  (Arch Linux)

# ============================================================
#  Environment (all shells)
# ============================================================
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

# ============================================================
#  Utility functions
# ============================================================
function backup --argument-names filename --description 'Copy a file or directory to NAME.bak'
    if test -z "$filename"
        echo "usage: backup <file>" >&2
        return 1
    end
    set -l target (string replace -r '/+$' '' -- $filename)
    command cp -ri -- $target $target.bak
end

function copy --description 'cp that handles a single source directory'
    if test (count $argv) -eq 2; and test -d "$argv[1]"
        command cp -r -- (string replace -r '/+$' '' -- $argv[1]) $argv[2]
    else
        command cp $argv
    end
end

# Everything below is for interactive sessions only
status is-interactive; or return

# ============================================================
#  Shell setup
# ============================================================
set -g fish_greeting

# User overrides
test -f ~/.fish_profile; and source ~/.fish_profile

# Prompt
type -q starship; and starship init fish | source

# Man pages
if type -q bat
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
    set -gx MANROFFOPT -c
else
    set -gx MANPAGER less
end

# ============================================================
#  History: !! and !$
# ============================================================
function __history_previous_command
    switch (commandline -t)
        case "!"
            commandline -t -- $history[1]
            commandline -f repaint
        case "*"
            commandline -i !
    end
end

function __history_previous_command_arguments
    switch (commandline -t)
        case "!"
            commandline -t ""
            commandline -f history-token-search-backward
        case "*"
            commandline -i '$'
    end
end

function fish_user_key_bindings
    for mode in default insert
        bind -M $mode ! __history_previous_command
        bind -M $mode '$' __history_previous_command_arguments
    end
    # In vi mode, "default" is normal mode: restore it
    if test "$fish_key_bindings" = fish_vi_key_bindings
        bind -M default --erase ! '$'
    end
end

# Timestamped history (leaves the built-in `history` command intact)
function hist --wraps history
    history --show-time='%F %T ' $argv
end

# ============================================================
#  Aliases
# ============================================================
if type -q eza
    alias ls 'eza -al --group-directories-first --icons'
    alias ll 'eza -l --group-directories-first --icons'
    alias la 'eza -a --group-directories-first --icons'
    alias lt 'eza -aT --group-directories-first --icons'
    alias gl 'eza -al --group-directories-first --icons --git --git-repos'
else
    alias ls 'ls --color=auto'
    alias ll 'ls -l'
    alias la 'ls -a'
end

alias .. 'cd ..'
alias ... 'cd ../..'
alias grep 'grep --color=auto'
alias wget 'wget -c'
alias tarnow 'tar -acf'
alias untar 'tar -xvf' # detects gz, xz, zst, bz2
alias q exit
alias cs clear

# Optional tools: alias only if installed
type -q tldr; and alias help tldr
type -q lazydocker; and alias ld lazydocker
type -q nvim; and alias nv nvim
type -q yazi; and alias yz 'yazi .'
type -q yt-dlp; and alias yt yt-dlp
type -q fastfetch; and alias ff fastfetch
type -q herdr; and alias hr herdr
type -q zeditor; and alias zed zeditor
type -q hwinfo; and alias hw 'hwinfo --short'
type -q journalctl; and alias jctl 'journalctl -p 3 -xb'

if type -q tmux
    alias tx tmux
    alias tl 'tmux ls'
    alias txk 'tmux kill-session'
end

# ============================================================
#  Arch Linux package management
# ============================================================
abbr -a pac 'sudo pacman -S'
abbr -a pacs 'pacman -Ss'
abbr -a paci 'pacman -Si'
abbr -a pacq 'pacman -Qs'
abbr -a pacr 'sudo pacman -Rns'
abbr -a pacu 'sudo pacman -Syu'
abbr -a pacown 'pacman -Qo'
abbr -a paclog 'less /var/log/pacman.log'

# AUR helper: prefer paru, fall back to yay
for helper in paru yay
    if type -q $helper
        abbr -a aur "$helper -S"
        abbr -a aurs "$helper -Ss"
        abbr -a auru "$helper -Syu"
        break
    end
end

# Full system upgrade: topgrade if present, else AUR helper, else pacman
function up --description 'Upgrade the system'
    if type -q topgrade
        topgrade $argv
    else if type -q paru
        paru -Syu $argv
    else if type -q yay
        yay -Syu $argv
    else
        sudo pacman -Syu $argv
    end
end

function orphans --description 'Review and remove orphaned packages'
    set -l pkgs (pacman -Qtdq)
    if test (count $pkgs) -eq 0
        echo "No orphaned packages."
        return 0
    end
    sudo pacman -Rns $pkgs
end

# paccache is part of pacman-contrib
type -q paccache; and alias cleancache 'sudo paccache -rk2'

# reflector refreshes the mirror list
type -q reflector; and alias mirrors 'sudo reflector --latest 20 --protocol https --sort rate --save /etc/pacman.d/mirrorlist'
