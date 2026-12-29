#!/bin/bash
# SSH solo con clave y accesible únicamente por Tailscale. Se puede repetir.
#   sudo acceso-remoto.sh              configurar
#   sudo acceso-remoto.sh --deshacer   apagar SSH y el firewall
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Ejecuta con sudo"; exit 1; }
CONF=/etc/ssh/sshd_config.d/00-solo-claves.conf

if [ "${1:-}" = --deshacer ]; then
    systemctl disable --now ssh
    rm -f "$CONF"
    ufw disable
    exit 0
fi
[ $# -eq 0 ] || { echo "Opción desconocida: $1"; exit 1; }

USUARIO="${SUDO_USER:?Ejecuta con sudo desde tu usuario}"
CLAVES="$(getent passwd "$USUARIO" | cut -d: -f6)/.ssh/authorized_keys"
[ -s "$CLAVES" ] || { echo "Falta $CLAVES con la clave pública del Mac"; exit 1; }
ip link show tailscale0 >/dev/null || { echo "Tailscale no está conectado"; exit 1; }

echo "== Firewall: solo se entra por Tailscale"
ufw default deny incoming
ufw default allow outgoing
ufw allow in on tailscale0
ufw --force enable

echo "== SSH: solo con clave y sin root"
cat > "$CONF" <<'CFG'
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
CFG
sshd -t
systemctl enable ssh
systemctl restart ssh

echo "== Resultado"
sshd -T | grep -E '^(passwordauthentication|kbdinteractiveauthentication|permitrootlogin|pubkeyauthentication) '
ufw status verbose
systemctl is-active ssh
