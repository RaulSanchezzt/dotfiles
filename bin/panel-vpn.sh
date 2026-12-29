#!/bin/sh
# Indicador del panel de Xfce: IP de la VPN del laboratorio (ver bin/vpn). Clic: copiarla.
# El de Kali muestra la primera interfaz que encuentra, que aquí es la de Tailscale.
ip="$(ip -4 -o addr show tun0 2>/dev/null | awk '{sub("/.*","",$4); print $4; exit}')"
[ -n "$ip" ] || { echo "<txt></txt><tool>VPN del laboratorio desconectada</tool>"; exit 0; }
nombre="$(systemctl show -p Description --value vpn-lab 2>/dev/null | tr '[:lower:]' '[:upper:]')"
[ "$nombre" = "VPN-LAB.SERVICE" ] && nombre=VPN
copiar="sh -c 'printf $ip | xclip -selection clipboard'"
echo "<icon>network-vpn-symbolic</icon><txt> $nombre $ip </txt>"
echo "<iconclick>$copiar</iconclick><txtclick>$copiar</txtclick>"
echo "<tool>Tu IP en el laboratorio (clic para copiar)</tool>"
