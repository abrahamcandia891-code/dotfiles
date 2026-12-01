#!/usr/bin/env bash
# Menú de pantallas (Hyprland + wofi): activar/desactivar la pantalla de la laptop
# y poner las pantallas en espejo. Detecta las pantallas solo (laptop = eDP/LVDS/DSI).
# Al desactivar la laptop, Hyprland mueve sus workspaces a la otra pantalla;
# al reactivarla, se devuelven los que tenía y se restaura su modo/posición/escala.

RUN="${XDG_RUNTIME_DIR:-/tmp}"
STATE="$RUN/pantalla-laptop-workspaces"
STATE_CFG="$RUN/pantalla-laptop-cfg"
STATE_ESPEJO="$RUN/pantalla-externo-workspaces"
STATE_ESPEJO_CFG="$RUN/pantalla-externo-cfg"
BACKDROP_PY="$HOME/.config/waybar/scripts/backdrop.py"

# Nombre de la pantalla de la laptop y de la primera pantalla externa
LAPTOP=$(hyprctl -j monitors all | python3 -c "import sys,json; print(next((m['name'] for m in json.load(sys.stdin) if m['name'].startswith(('eDP','LVDS','DSI'))),''))")
EXTERNO=$(hyprctl -j monitors all | python3 -c "import sys,json; print(next((m['name'] for m in json.load(sys.stdin) if m['name']!='$LAPTOP'),''))")

# Campos Lua (output, mode, position, scale) con la configuración actual de una pantalla
cfg_de() {
    hyprctl -j monitors all | python3 -c "
import sys,json
for m in json.load(sys.stdin):
    if m['name']=='$1':
        print('output = \"%s\", mode = \"%dx%d@%.2f\", position = \"%dx%d\", scale = \"%g\"' % (m['name'],m['width'],m['height'],m['refreshRate'],m['x'],m['y'],m['scale']))"
}
cfg_auto() { echo "output = \"$1\", mode = \"preferred\", position = \"auto\", scale = \"auto\""; }

notify() { hyprctl notify 1 3000 "rgb(33ccff)" "$1" >/dev/null; }

laptop_activa() {
    hyprctl -j monitors | python3 -c "import sys,json; sys.exit(0 if any(m['name']=='$LAPTOP' for m in json.load(sys.stdin)) else 1)"
}

desactivar() {
    en_espejo && espejo_off
    # Necesita al menos otra pantalla activa
    local otras
    otras=$(hyprctl -j monitors | python3 -c "import sys,json; print(sum(1 for m in json.load(sys.stdin) if m['name']!='$LAPTOP'))")
    if [ "$otras" -lt 1 ]; then notify "No hay otra pantalla activa"; return; fi
    # Guardar los workspaces que estaban en la laptop
    hyprctl -j workspaces | python3 -c "import sys,json; print(' '.join(str(w['id']) for w in json.load(sys.stdin) if w['monitor']=='$LAPTOP' and w['id']>0))" > "$STATE"
    cfg_de "$LAPTOP" > "$STATE_CFG"
    hyprctl eval "hl.monitor({ output = \"$LAPTOP\", disabled = true })" >/dev/null
    notify "Pantalla de la laptop desactivada"
}

activar() {
    local cfg; cfg=$(cat "$STATE_CFG" 2>/dev/null); [ -n "$cfg" ] || cfg=$(cfg_auto "$LAPTOP")
    hyprctl eval "hl.monitor({ $cfg, disabled = false })" >/dev/null
    rm -f "$STATE_CFG"
    sleep 0.5
    if [ -s "$STATE" ]; then
        for ws in $(cat "$STATE"); do
            hyprctl eval "hl.dispatch(hl.dsp.workspace.move({ workspace = \"$ws\", monitor = \"$LAPTOP\" }))" >/dev/null 2>&1 \
              || hyprctl dispatch moveworkspacetomonitor "$ws $LAPTOP" >/dev/null 2>&1
        done
        rm -f "$STATE"
    fi
    notify "Pantalla de la laptop activada"
}

en_espejo() {
    hyprctl -j monitors all | python3 -c "import sys,json; sys.exit(0 if any(m['name']=='$EXTERNO' and str(m.get('mirrorOf','none'))!='none' for m in json.load(sys.stdin)) else 1)"
}

espejo_on() {
    laptop_activa || activar
    hyprctl -j workspaces | python3 -c "import sys,json; print(' '.join(str(w['id']) for w in json.load(sys.stdin) if w['monitor']=='$EXTERNO' and w['id']>0))" > "$STATE_ESPEJO"
    cfg_de "$EXTERNO" > "$STATE_ESPEJO_CFG"
    hyprctl eval "hl.monitor({ $(cat "$STATE_ESPEJO_CFG"), mirror = \"$LAPTOP\" })" >/dev/null
    notify "Pantallas en espejo"
}

espejo_off() {
    local cfg; cfg=$(cat "$STATE_ESPEJO_CFG" 2>/dev/null); [ -n "$cfg" ] || cfg=$(cfg_auto "$EXTERNO")
    hyprctl eval "hl.monitor({ $cfg, mirror = \"\" })" >/dev/null
    rm -f "$STATE_ESPEJO_CFG"
    sleep 0.5
    if [ -s "$STATE_ESPEJO" ]; then
        for ws in $(cat "$STATE_ESPEJO"); do
            hyprctl eval "hl.dispatch(hl.dsp.workspace.move({ workspace = \"$ws\", monitor = \"$EXTERNO\" }))" >/dev/null 2>&1
        done
        rm -f "$STATE_ESPEJO"
    fi
    notify "Pantallas extendidas"
}

# Toggle: si el menú ya está abierto, cerrarlo
if pkill -x wofi; then exit 0; fi

if [ -z "$LAPTOP" ] || [ -z "$EXTERNO" ]; then
    notify "Se necesita la pantalla de la laptop y otra pantalla conectada"; exit 1
fi

if laptop_activa; then estado="activa"; else estado="apagada"; fi
if en_espejo; then espejo_opt="󰍺  Quitar espejo (extender)"; else espejo_opt="󰍺  Pantallas en espejo"; fi

[ -f "$BACKDROP_PY" ] && { python3 "$BACKDROP_PY" & BACKDROP=$!; }
trap '[ -n "$BACKDROP" ] && kill $BACKDROP 2>/dev/null' EXIT

choice=$(printf "󰍹  Activar laptop\n󰶐  Desactivar laptop\n󰑓  Alternar (ahora: %s)\n%s" "$estado" "$espejo_opt" | wofi --dmenu \
    --conf "$HOME/.config/wofi/pantalla.conf" \
    --style "$HOME/.config/wofi/powermenu.css" \
    --cache-file /dev/null --hide-search)

[ -n "$BACKDROP" ] && kill $BACKDROP 2>/dev/null

case "$choice" in
    *"Activar laptop")    laptop_activa || activar ;;
    *"Desactivar laptop") laptop_activa && desactivar ;;
    *"Pantallas en espejo") espejo_on ;;
    *"Quitar espejo"*)     espejo_off ;;
    *Alternar*)           if laptop_activa; then desactivar; else activar; fi ;;
esac
