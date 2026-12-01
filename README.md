# Dotfiles: Hyprland + waybar + wofi + hyprpaper

Barra negra con letras e íconos blancos, menú de apagado y selector de fondos con wofi
(se cierran con clic afuera o Esc), indicadores de red (cable/wifi), volumen y brillo.

## Instalar en otra computadora (Arch Linux)

    git clone <este repo> ~/dotfiles   # o copia la carpeta
    ~/dotfiles/install.sh

Lo que ya exista se respalda con sufijo `.bak-FECHA` antes de reemplazarse.

## Atajos

| Acción | Cómo |
|---|---|
| Menú de apagado | clic en ⏻ en waybar |
| Cambiar fondo | clic en 󰸉 en waybar o `SUPER + W` |
| Menú de pantallas (apagar/encender laptop, espejo) | `SUPER + D` |
| Red | clic en el ícono (nmtui), clic derecho (nm-connection-editor) |
| Volumen | clic para silenciar, rueda para subir/bajar |
| Brillo | rueda sobre el indicador o teclas de brillo |

## Contenido

- `.config/waybar/`: config, estilos y scripts (`powermenu.sh`, `wallpaper.sh`, `wallpaper-daemon.sh`, `backdrop.py`)
- `.config/wofi/`: estilo y config de los menús
- `.config/hypr/hyprland.lua`: arranca waybar y el daemon de fondos, atajos `SUPER + W` y `SUPER + D`
- `.config/hypr/scripts/pantalla.sh`: menú de pantallas (detecta la laptop y la pantalla externa solo)
- `Wallpapers/`: los fondos (`.default` = el fondo que se pone al instalar)
