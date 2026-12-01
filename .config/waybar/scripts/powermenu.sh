#!/usr/bin/env bash
# Menú de apagado con wofi. Se cierra con Esc, con clic fuera, o pulsando de nuevo el botón.

DIR="$HOME/.config/waybar/scripts"

# Si ya hay un wofi abierto, cerrarlo (toggle)
if pkill -x wofi; then exit 0; fi

# Fondo transparente que cierra wofi al hacer clic fuera del menú
python3 "$DIR/backdrop.py" &
BACKDROP=$!
trap 'kill $BACKDROP 2>/dev/null' EXIT

opts=""
command -v hyprlock >/dev/null && opts+="󰌾  Bloquear\n"
opts+="󰍃  Cerrar sesión\n󰤄  Suspender\n󰜉  Reiniciar\n󰐥  Apagar"

choice=$(printf "$opts" | wofi --dmenu \
    --conf "$HOME/.config/wofi/powermenu.conf" \
    --style "$HOME/.config/wofi/powermenu.css" \
    --cache-file /dev/null --hide-search)

kill $BACKDROP 2>/dev/null

case "$choice" in
    *Bloquear)      hyprlock ;;
    *"Cerrar sesión") hyprctl dispatch 'hl.dsp.exit()' ;;
    *Suspender)     systemctl suspend ;;
    *Reiniciar)     systemctl reboot ;;
    *Apagar)        systemctl poweroff ;;
esac
