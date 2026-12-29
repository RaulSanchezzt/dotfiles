#!/bin/bash
# Usa LightDM (X11) en vez de GDM (Wayland) como pantalla de inicio de sesión,
# para poder iniciar sesión con RustDesk tras un reinicio. Se aplica al reiniciar.
#   sudo pantalla-inicio.sh              configurar
#   sudo pantalla-inicio.sh --deshacer   volver a GDM
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Ejecuta con sudo"; exit 1; }
CONF=/etc/lightdm/lightdm.conf.d/50-kali.conf
MONITOR=/usr/local/bin/monitor-principal.sh

usar() {  # nombre de la unidad, ruta del programa
    [ -x "$2" ] || { echo "Falta $2"; exit 1; }
    echo "$2" > /etc/X11/default-display-manager
    ln -sfn "/usr/lib/systemd/system/$1.service" /etc/systemd/system/display-manager.service
    systemctl daemon-reload
}

case "${1:-}" in
--deshacer)
    usar gdm3 /usr/sbin/gdm3
    rm -f "$CONF" "$MONITOR"
    echo "GDM volverá al reiniciar"
    exit 0 ;;
"") ;;
*) echo "Opción desconocida: $1"; exit 1 ;;
esac

[ -f /usr/share/xsessions/xfce.desktop ] || { echo "Falta la sesión de Xfce"; exit 1; }
# Copia propiedad de root: LightDM la ejecuta como root antes de iniciar sesión
install -m755 "$(dirname "$(readlink -f "$0")")/monitor-principal.sh" "$MONITOR"
mkdir -p "$(dirname "$CONF")"
cat > "$CONF" <<CFG
[Seat:*]
user-session=xfce
display-setup-script=$MONITOR
CFG
usar lightdm /usr/sbin/lightdm
echo "LightDM se usará al reiniciar"
