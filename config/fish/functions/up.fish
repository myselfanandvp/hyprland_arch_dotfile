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
