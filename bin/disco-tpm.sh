#!/bin/bash
# Abre el disco cifrado (LUKS2) al arrancar con el chip TPM 2.0, sin escribir la clave.
# La contraseña actual NO se toca: si el TPM falla, el arranque la pide como siempre.
#
#   sudo disco-tpm.sh              configurar
#   sudo disco-tpm.sh --estado     ver y probar
#   sudo disco-tpm.sh --deshacer   quitar la clave del TPM
#
# Riesgo: quien se lleve el portátil entero podrá arrancarlo sin la clave del disco.
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Ejecuta con sudo"; exit 1; }
KERNEL="$(uname -r)"

# Partición cifrada: la única de tipo crypto_LUKS
mapfile -t discos < <(lsblk -rpno NAME,FSTYPE | awk '$2=="crypto_LUKS"{print $1}')
[ ${#discos[@]} -eq 1 ] || { echo "Esperaba una partición LUKS y hay ${#discos[@]}"; exit 1; }
DEV="${discos[0]}"

ranura() { clevis luks list -d "$DEV" 2>/dev/null | awk -F: '/tpm2/{print $1; exit}'; }
probar() { clevis luks pass -d "$DEV" -s "$1" | cryptsetup open --test-passphrase --key-slot "$1" --key-file - "$DEV"; }

case "${1:-}" in
--estado)
    command -v clevis >/dev/null || { echo "Sin configurar"; exit 0; }
    s=$(ranura); [ -n "$s" ] || { echo "Sin configurar"; exit 0; }
    if probar "$s"; then echo "Ranura $s: el TPM abre $DEV"; else echo "Ranura $s: el TPM NO abre $DEV"; exit 1; fi
    exit 0 ;;
--deshacer)
    s=$(ranura); [ -n "$s" ] || { echo "No hay nada que deshacer"; exit 0; }
    clevis luks unbind -d "$DEV" -s "$s"
    [ -z "$(ranura)" ] || { echo "Cancelado: la clave del TPM sigue puesta"; exit 1; }
    echo "Hecho: el arranque volverá a pedir la contraseña"
    exit 0 ;;
"") ;;
*) echo "Opción desconocida: $1"; exit 1 ;;
esac

cryptsetup isLuks --type luks2 "$DEV" || { echo "$DEV no es LUKS2"; exit 1; }
[ "$(cat /sys/class/tpm/tpm0/tpm_version_major 2>/dev/null)" = 2 ] || { echo "No hay TPM 2.0"; exit 1; }

echo "== 1/4 Copia de la cabecera de $DEV"
COPIA="/root/luks-cabecera-$(date +%Y%m%d-%H%M%S).img"
(umask 077; cryptsetup luksHeaderBackup "$DEV" --header-backup-file "$COPIA")
echo "$COPIA"

echo "== 2/4 Programas"
apt-get install -y clevis-luks clevis-tpm2 clevis-initramfs

echo "== 3/4 Clave en el TPM"
s=$(ranura)
if [ -z "$s" ]; then
    echo "Escribe la contraseña ACTUAL del disco (la del arranque) cuando la pida."
    clevis luks bind -d "$DEV" tpm2 '{"pcr_bank":"sha256","pcr_ids":"7"}'
    s=$(ranura)
fi
[ -n "$s" ] && probar "$s" || { echo "El TPM no abre el disco. Tu contraseña sigue valiendo."; exit 1; }
echo "Ranura $s: el TPM abre el disco"

echo "== 4/4 Arranque del kernel $KERNEL (los demás no se tocan)"
update-initramfs -u -k "$KERNEL"
lista=$(lsinitramfs "/boot/initrd.img-$KERNEL")
for f in clevis-decrypt-tpm2 clevis-luks-unlock tpm2_unseal libtss2-tcti-device local-top/clevis; do
    grep -q "$f" <<<"$lista" || { echo "Falta $f en el arranque: seguirá pidiendo la contraseña"; exit 1; }
done
echo
echo "Listo. Reinicia estando delante: debería arrancar solo en unos segundos."
echo "Si pide la contraseña, escríbela como siempre."
