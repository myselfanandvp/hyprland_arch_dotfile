#!/usr/bin/env bash
# Open an app, or close it if it is already running.  Usage: toggle.sh <name>
set -u

# toggle <pgrep flag> <pattern> <command...>
toggle() {
    local flag=$1 pattern=$2
    shift 2
    if pgrep "$flag" "$pattern" >/dev/null; then
        pkill "$flag" "$pattern"
    else
        "$@" &
    fi
}

pick_color() {
    local color
    color=$(hyprpicker -a -f hex) # -a copies to the clipboard
    [ -n "$color" ] && notify-send "Color picked" "$color"
}

case ${1:-} in
    term) toggle -f float-term kitty --title=float-term ;;
    btop) toggle -x btop kitty --title=btop-float btop ;;
    yazi) toggle -x yazi kitty --title=yazi-float -e yazi ;;
    files) toggle -f luciole luciole ;;
    picker)
        if pgrep -x hyprpicker >/dev/null; then pkill -x hyprpicker; else pick_color; fi
        ;;
    *) echo "usage: toggle.sh term|btop|yazi|files|picker" >&2; exit 2 ;;
esac
