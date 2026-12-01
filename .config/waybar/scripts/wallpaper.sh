#!/usr/bin/env bash
# Selector de fondo: elige una imagen de ~/Wallpapers con wofi y la aplica
# a TODAS las pantallas. Se guarda en hyprpaper.conf para que persista siempre.
DIR="$HOME/Wallpapers"
CONF="$HOME/.config/hypr/hyprpaper.conf"
STATE="$HOME/.config/hypr/current-wallpaper"

apply() {
    local img="$1"
    [ -f "$img" ] || { notify-send "Fondo" "No existe: $img" 2>/dev/null; exit 1; }
    cat > "$CONF" <<CONF
# Generado por ~/.config/waybar/scripts/wallpaper.sh
splash = false
ipc = true

# monitor vacío = se aplica a todas las pantallas (también a las que conectes después)
wallpaper {
    monitor =
    path = $img
    fit_mode = cover
}
CONF
    echo "$img" > "$STATE"
    # El daemon relanza hyprpaper, que lee el nuevo fondo
    [ "$2" = "--no-restart" ] || pkill -x hyprpaper
}

if [ "$1" = "--apply" ]; then apply "$2" "$3"; exit; fi

# Toggle: si ya hay un wofi abierto, cerrarlo
if pkill -x wofi; then exit 0; fi

python3 "$HOME/.config/waybar/scripts/backdrop.py" &
BACKDROP=$!
trap 'kill $BACKDROP 2>/dev/null' EXIT

current="$(basename "$(cat "$STATE" 2>/dev/null)")"
choice=$(python3 "$HOME/.config/waybar/scripts/thumbs.py" "$DIR" "$HOME/.cache/wallpaper-thumbs" |
    sed "s|:text:$current\$|:text:$current  (actual)|" |
    wofi --dmenu --prompt "Fondo" \
        --conf "$HOME/.config/wofi/wallpaper.conf" \
        --style "$HOME/.config/wofi/wallpaper.css" \
        --cache-file /dev/null)

kill $BACKDROP 2>/dev/null
choice="${choice##*:text:}"   # wofi puede devolver la línea completa
choice="${choice%  (actual)}"
[ -n "$choice" ] && apply "$DIR/$choice"
