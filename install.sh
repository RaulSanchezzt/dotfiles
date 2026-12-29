#!/bin/bash
# Instala los programas de esta máquina. Ejecutar como usuario normal: pide sudo.
# Se puede repetir. No activa el firewall ni SSH, ni inicia sesión en nada.
# El paquete de RustDesk sí activa su propio servicio.
set -uo pipefail
[ "$(id -u)" -ne 0 ] || { echo "Ejecuta sin sudo"; exit 1; }
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fallos=()

sudo apt-get update || exit 1
# Uno a uno: si apt no encuentra un paquete, cancela la orden entera
while read -r p; do
    sudo apt-get install -y "$p" </dev/null || fallos+=("$p")
done < <(grep -vE '^[[:space:]]*(#|$)' "$DOTFILES/packages.txt")

# Starship no está en los repositorios de Kali: versión oficial, comprobando su hash
if ! [ -x "$HOME/.local/bin/starship" ]; then
    t=$(mktemp -d)
    f=starship-x86_64-unknown-linux-musl.tar.gz
    u=https://github.com/starship/starship/releases/latest/download/$f
    if curl -fsSL "$u" -o "$t/$f" && curl -fsSL "$u.sha256" -o "$t/sum" &&
       echo "$(awk '{print $1}' "$t/sum")  $t/$f" | sha256sum -c - && tar xzf "$t/$f" -C "$t"; then
        install -Dm755 "$t/starship" "$HOME/.local/bin/starship"
    else
        fallos+=(starship)
    fi
    rm -rf "$t"
fi

# RustDesk tampoco está en Kali: .deb oficial con versión y hash fijos.
# Para cambiar de versión hay que cambiar los dos valores (ver README).
if ! command -v rustdesk >/dev/null; then
    v=1.5.5
    h=351ad84e10042e061170287ef5332c9fd8d2c8a41596441ea1fefbc452f4f26f
    t=$(mktemp -d)
    f=rustdesk-$v-x86_64.deb
    chmod 755 "$t"   # apt lee el archivo con el usuario _apt
    if curl -fsSL "https://github.com/rustdesk/rustdesk/releases/download/$v/$f" -o "$t/$f" &&
       echo "$h  $t/$f" | sha256sum -c - && chmod 644 "$t/$f"; then
        sudo apt-get install -y "$t/$f" </dev/null || fallos+=(rustdesk)
    else
        fallos+=(rustdesk)
    fi
    rm -rf "$t"
fi

command -v tailscale >/dev/null || curl -fsSL https://tailscale.com/install.sh | sh || fallos+=(tailscale)
[ -x "$HOME/.local/bin/claude" ] || curl -fsSL https://claude.ai/install.sh | bash || fallos+=(claude)

[ -x /usr/bin/kitty ] && sudo update-alternatives --set x-terminal-emulator /usr/bin/kitty
r=/usr/share/wordlists/rockyou.txt
[ -f $r ] || sudo gunzip -k $r.gz || fallos+=(rockyou)

# Fondos propios, junto a los de Kali para elegirlos en Ajustes > Escritorio
sudo install -m644 "$DOTFILES"/wallpapers/* /usr/share/backgrounds/kali-16x9/ || fallos+=(fondos)

if [ ${#fallos[@]} -gt 0 ]; then echo "Han fallado: ${fallos[*]}"; exit 1; fi
echo "Todo instalado"
