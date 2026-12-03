function orphans --description 'Review and remove orphaned packages'
    set -l pkgs (pacman -Qtdq)
    if test (count $pkgs) -eq 0
        echo "No orphaned packages."
        return 0
    end
    sudo pacman -Rns $pkgs
end
