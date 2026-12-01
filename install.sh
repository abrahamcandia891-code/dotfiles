#!/usr/bin/env bash
# Instala esta configuración (Hyprland + waybar + wofi + hyprpaper) en otra computadora Arch.
set -e
DOT="$(cd "$(dirname "$0")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"

echo "==> Instalando paquetes"
sudo pacman -S --needed hyprland waybar wofi hyprpaper brightnessctl kitty \
    networkmanager nm-connection-editor wireplumber libnotify \
    python-gobject gtk3 gtk-layer-shell ttf-jetbrains-mono-nerd

backup() { [ -e "$1" ] && mv "$1" "$1.bak-$STAMP" && echo "   respaldo: $1.bak-$STAMP"; return 0; }

echo "==> Copiando configuración (lo que exista se respalda como .bak-$STAMP)"
mkdir -p "$HOME/.config/hypr"
for d in waybar wofi; do
    backup "$HOME/.config/$d"
    cp -r "$DOT/.config/$d" "$HOME/.config/$d"
done
backup "$HOME/.config/hypr/hyprland.lua"
cp "$DOT/.config/hypr/hyprland.lua" "$HOME/.config/hypr/hyprland.lua"
mkdir -p "$HOME/.config/hypr/scripts"
cp "$DOT/.config/hypr/scripts/"* "$HOME/.config/hypr/scripts/"
chmod +x "$HOME/.config/hypr/scripts/"*
chmod +x "$HOME/.config/waybar/scripts/"*

echo "==> Copiando fondos a ~/Wallpapers"
mkdir -p "$HOME/Wallpapers"
cp -n "$DOT/Wallpapers/"* "$HOME/Wallpapers/"

echo "==> Fondo por defecto"
backup "$HOME/.config/hypr/hyprpaper.conf"
"$HOME/.config/waybar/scripts/wallpaper.sh" --apply "$HOME/Wallpapers/$(cat "$DOT/Wallpapers/.default")" --no-restart

sudo systemctl enable --now NetworkManager

echo "==> Listo. Cierra sesión y entra a Hyprland."
