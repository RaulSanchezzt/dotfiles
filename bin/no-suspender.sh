#!/bin/bash
# Evita que el portatil se suspenda (uso con tapa cerrada). Ejecutar con sudo.
# Deshacer: sudo no-suspender.sh --deshacer
set -e
[ "$(id -u)" -eq 0 ] || { echo "Ejecuta con sudo"; exit 1; }
T="sleep.target suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target"
L=/etc/systemd/logind.conf.d/50-tapa-cerrada.conf
U=/etc/UPower/UPower.conf
if [ "$1" = --deshacer ]; then
    systemctl unmask $T
    rm -f "$L"
    [ -f "$U.orig" ] && mv "$U.orig" "$U"
else
    mkdir -p "$(dirname "$L")"
    cat > "$L" <<'CONF'
[Login]
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
HandleSuspendKey=ignore
HandleHibernateKey=ignore
IdleAction=ignore
CONF
    systemctl mask $T
    # Bateria al 2%: apagado limpio (la suspension ya no esta disponible)
    [ -f "$U.orig" ] || cp -a "$U" "$U.orig"
    sed -i 's/^CriticalPowerAction=.*/CriticalPowerAction=PowerOff/' "$U"
fi
# HUP recarga la configuracion sin cerrar la sesion
systemctl kill -s HUP systemd-logind
systemctl restart upower
sleep 1
echo "--- Resultado"
systemctl is-enabled $T || true
busctl get-property org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager HandleLidSwitch HandleLidSwitchDocked
upower -d | grep critical-action
