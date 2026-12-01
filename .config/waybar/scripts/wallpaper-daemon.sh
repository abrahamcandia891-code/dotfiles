#!/usr/bin/env bash
# Mantiene hyprpaper siempre vivo: si se cierra o se cae, lo vuelve a lanzar
# (y vuelve a leer ~/.config/hypr/hyprpaper.conf, con el último fondo elegido).
# Solo una instancia
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/wallpaper-daemon.lock"
flock -n 9 || exit 0

CONF="$HOME/.config/hypr/hyprpaper.conf"
[ -f "$CONF" ] || "$HOME/.config/waybar/scripts/wallpaper.sh" --apply "$(ls "$HOME/Wallpapers"/* | head -n1)" --no-restart

while true; do
    hyprpaper
    sleep 0.5
done
