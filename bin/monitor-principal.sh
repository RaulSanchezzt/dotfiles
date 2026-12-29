#!/bin/sh
# Con monitor externo HDMI-1 y la tapa cerrada: usa solo HDMI-1.
# Con la tapa abierta: HDMI-1 principal y el portatil a la derecha.
# Sin monitor externo: enciende la pantalla del portatil.
if xrandr --query | grep -q '^HDMI-1 connected'; then
    if grep -q closed /proc/acpi/button/lid/*/state 2>/dev/null; then
        xrandr --output HDMI-1 --auto --primary --pos 0x0 --output eDP-1 --off
    else
        xrandr --output HDMI-1 --auto --primary --pos 0x0 \
               --output eDP-1 --auto --right-of HDMI-1
    fi
else
    xrandr --output eDP-1 --auto --primary
fi
