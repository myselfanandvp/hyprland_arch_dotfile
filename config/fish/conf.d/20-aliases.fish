status is-interactive; or return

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
