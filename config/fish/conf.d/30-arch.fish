status is-interactive; or return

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

# paccache is part of pacman-contrib
type -q paccache; and alias cleancache 'sudo paccache -rk2'

# reflector refreshes the mirror list
type -q reflector; and alias mirrors 'sudo reflector --latest 20 --protocol https --sort rate --save /etc/pacman.d/mirrorlist'
