#!/bin/bash
# Aplica el estilo y la energía de Xfce. Ejecutar dentro de la sesión gráfica.
set -e
s() { xfconf-query -c "$1" -p "$2" -n -t "$3" -s "$4"; }
s xsettings /Net/ThemeName string Kali-Green-Dark
s xsettings /Net/IconThemeName string Flat-Remix-Green-Dark
s xsettings /Gtk/FontName string "Hack 10"
s xsettings /Gtk/MonospaceFontName string "Hack 10"
s xfwm4 /general/theme string Kali-Green-Dark
s xfwm4 /general/title_font string "Hack Bold 9"
# Sin suspensión por inactividad
s xfce4-power-manager /xfce4-power-manager/inactivity-on-ac uint 0
s xfce4-power-manager /xfce4-power-manager/inactivity-on-battery uint 0
s xfce4-power-manager /xfce4-power-manager/logind-handle-lid-switch bool true
echo "Estilo y energía aplicados"
