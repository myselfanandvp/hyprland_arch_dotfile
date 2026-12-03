# Timestamped history (leaves the built-in `history` command intact)
function hist --wraps history
    history --show-time='%F %T ' $argv
end
