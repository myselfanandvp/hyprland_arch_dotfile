status is-interactive; or return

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
