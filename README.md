# Kali

Configuración completa de mi portátil con Kali Linux para practicar hacking ético. Este documento está pensado para que **Claude Code pueda reconstruir la máquina desde cero** leyéndolo. Lo mantiene el agente [`repo`](claude/agents/repo.md).

> Repositorio público: aquí no hay contraseñas, claves, archivos `.ovpn` ni enlaces privados. Lo que falta aparece como `__MARCADOR__`.

## Índice

1. [La máquina](#la-máquina)
2. [Reconstruir desde cero](#reconstruir-desde-cero)
3. [Estructura](#estructura)
4. [Programas](#programas)
5. [Claude Code](#claude-code)
6. [Shell: alias y prompt](#shell-alias-y-prompt)
7. [Atajos de teclado](#atajos-de-teclado)
8. [Escritorio Xfce](#escritorio-xfce)
9. [Pantalla y suspensión](#pantalla-y-suspensión)
10. [Desbloqueo del disco con el TPM](#desbloqueo-del-disco-con-el-tpm)
11. [Pendiente](#pendiente)

## La máquina

- MSI Modern 15 B12M, 16 GB de RAM, SSD de 512 GB, CPU Intel con VT-x.
- Kali rolling con Xfce sobre X11. Usuario `raul`, shell zsh.
- Disco cifrado con LUKS y LVM: **tras cada reinicio hay que escribir la clave delante del equipo**, y hasta entonces no hay acceso remoto. Para evitarlo está preparado, pero todavía sin ejecutar, el [desbloqueo con el TPM](#desbloqueo-del-disco-con-el-tpm).
- La pantalla está rota: se usa siempre con la tapa cerrada, monitor en `HDMI-1`, teclado y ratón externos. No debe suspenderse nunca.

## Reconstruir desde cero

**Instrucciones para Claude:** sigue los pasos en orden y comprueba cada uno antes de pasar al siguiente. Los marcados con 👤 los hace el usuario, porque piden contraseña o iniciar sesión. Si el usuario no se llama `raul`, cambia antes las rutas que muestra `grep -rn /home/raul ~/dotfiles`. En otro hardware, revisa la salida de `xrandr` y adapta `bin/monitor-principal.sh`. No des por hecho lo que está en [Pendiente](#pendiente).

1. 👤 Instalar Kali con Xfce y disco cifrado. Después, actualizar:

   ```bash
   sudo apt update && sudo apt full-upgrade -y && sudo reboot
   ```

2. 👤 Instalar Claude Code, ejecutar `claude` e iniciar sesión:

   ```bash
   curl -fsSL https://claude.ai/install.sh | bash
   ```

3. Clonar esta rama. La ruta debe ser `~/dotfiles`:

   ```bash
   git clone -b kali https://github.com/RaulSanchezzt/dotfiles.git ~/dotfiles
   ```

4. 👤 Instalar los programas. Al final dice si alguno ha fallado:

   ```bash
   ~/dotfiles/install.sh
   ```

5. Enlazar la configuración. Lo que sustituye queda en `~/.dotfiles-backup/`:

   ```bash
   ~/dotfiles/link.sh
   ```

6. Poner el enlace de la página "Kali" de Notion en `~/.claude/agents/writer.md`, donde dice `__NOTION_KALI_URL__`. Pedírselo al usuario o buscar la página con el conector.

7. Aplicar el escritorio, dentro de la sesión gráfica: `~/dotfiles/xfce/aplicar.sh`. Para el panel, ver [Escritorio Xfce](#escritorio-xfce).

8. 👤 Impedir la suspensión: `sudo ~/.local/bin/no-suspender.sh`

9. 👤 Crear una clave SSH, añadir la **pública** en GitHub → Settings → SSH keys y pasar el repositorio a SSH:

   ```bash
   ssh-keygen -t ed25519
   cat ~/.ssh/id_ed25519.pub
   ssh -T git@github.com
   git -C ~/dotfiles remote set-url origin git@github.com:RaulSanchezzt/dotfiles.git
   ```

   Antes de aceptar la huella de GitHub, compararla con la de su [documentación](https://docs.github.com/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints).

10. 👤 Conectar Tailscale: `sudo tailscale up`

11. 👤 Primer punto de restauración: `sudo timeshift --create --comments "Kali limpio"`

12. 👤 Opcional: abrir el disco al arrancar sin escribir la clave. Leer antes los riesgos en [Desbloqueo del disco con el TPM](#desbloqueo-del-disco-con-el-tpm) y hacerlo con la máquina ya actualizada:

    ```bash
    sudo ~/.local/bin/disco-tpm.sh
    ```

13. Cerrar sesión, volver a entrar y comprobar:

    ```bash
    ~/dotfiles/link.sh                      # todo "ok"
    systemctl is-enabled suspend.target     # masked
    readlink /etc/alternatives/x-terminal-emulator   # /usr/bin/kitty
    tailscale status
    claude mcp list
    ```

## Estructura

| Ruta | Qué es | Dónde va |
| --- | --- | --- |
| `install.sh`, `packages.txt` | Instalan los programas | |
| `link.sh` | Enlaza la configuración; se puede repetir | |
| `.gitconfig` | Identidad y editor de Git | `~/.gitconfig` |
| `zsh/kali.zsh` | Alias, fzf y prompt | Lo carga `~/.zshrc` |
| `zsh/starship.toml` | Iconos del prompt | `STARSHIP_CONFIG` |
| `kitty/` | Terminal y sus 4 pestañas iniciales | `~/.config/kitty/` |
| `alacritty/`, `tmux/` | Terminal alternativa | `~/.config/` |
| `bin/` | Scripts propios | `~/.local/bin/` |
| `autostart/`, `applications/` | Inicio automático y menú | `~/.config/autostart/`, `~/.local/share/applications/` |
| `xfce/` | Estilo y panel | Se aplica a mano |
| `wallpapers/` | 19 fondos de pantalla | `/usr/share/backgrounds/kali-16x9/` |
| `claude/` | Instrucciones y agentes de Claude | `~/.claude/` |
| `hooks/pre-commit` | Frena commits con posibles datos privados | Lo activa `link.sh` |

Como son enlaces, editar `~/.config/kitty/kitty.conf` es editar el repositorio.

## Programas

| Programa | Para qué | Instalación |
| --- | --- | --- |
| kitty | Terminal principal | apt |
| alacritty + tmux | Terminal alternativa; las pestañas las pone tmux | apt |
| chromium | Abre Notion como aplicación | apt |
| timeshift | Puntos de restauración | apt |
| flatpak | Aplicaciones Flatpak (ninguna por ahora) | apt |
| bat, eza | `cat` y `ls` con colores | apt |
| fzf | Búsqueda en historial y archivos | apt |
| ufw | Firewall, sin activar | apt |
| seclists, wordlists | Listas de palabras; `rockyou.txt` descomprimido | apt |
| Starship | Prompt | Versión oficial en `~/.local/bin` |
| Tailscale | Red privada para el acceso remoto; instalado y conectado | Script oficial |
| clevis | Abre el disco con el TPM. Opcional, aún sin instalar | Lo instala `bin/disco-tpm.sh` |
| Claude Code | Asistente | Script oficial |

**Starship no está en los repositorios de Kali.** Si se pide a apt junto a otros paquetes, apt cancela la orden entera y no instala ninguno. Por eso `install.sh` va uno a uno y descarga Starship de GitHub comprobando su SHA-256.

## Claude Code

### Instrucciones globales

[`claude/CLAUDE.md`](claude/CLAUDE.md) se aplica a todas las sesiones. Pide lanzar los dos agentes sin que haya que recordárselo.

### Agentes

| Agente | Qué hace | Permisos |
| --- | --- | --- |
| [`writer`](claude/agents/writer.md) | Apunta en la página "Kali" de Notion lo aprendido y lo que se hace en la máquina | Solo leer y escribir en Notion |
| [`repo`](claude/agents/repo.md) | Mantiene este repositorio y su README, con commit y push | Archivos y terminal |

Son archivos Markdown en `~/.claude/agents/`. Tras añadir uno, conviene abrir una sesión nueva. `writer.md` se copia en lugar de enlazarse porque el local lleva un enlace privado.

### Skills, plugins y comandos

- **`book-summarizer`**: skill propia que resume libros para Notion. Está subida a la cuenta de claude.ai y se sincroniza al iniciar sesión.
- Las skills de documentos (docx, pdf, pptx, xlsx...) también llegan con la cuenta. No se copian aquí.
- El marketplace oficial `anthropics/claude-plugins-official` está añadido.
- No hay comandos propios (`~/.claude/commands`) ni atajos propios (`~/.claude/keybindings.json`).

### Conectores

Notion, Gmail, Google Drive, Google Sheets y Claude Docs. Se activan en claude.ai → Ajustes → Conectores y aparecen solos en Claude Code. Se comprueban con `/mcp`. `writer` necesita el de Notion.

### Ajustes

- `~/.claude/settings.json` solo contiene `{"theme": "auto"}`.
- **Aviso de confianza:** kitty abre Claude en la carpeta personal, donde aceptar el aviso no queda guardado y sale siempre. Se quita así, con Claude cerrado:

  ```bash
  cp -p ~/.claude.json ~/.claude.json.bak-trust
  t=$(mktemp ~/.claude.json.XXXX)
  jq --arg h "$HOME" '.projects[$h].hasTrustDialogAccepted=true' ~/.claude.json > "$t" && mv "$t" ~/.claude.json
  ```

  La confianza vale también para las subcarpetas: revisa los repositorios de desconocidos antes de abrir Claude en ellos. Para deshacerlo, ponerlo a `false`.
- La memoria de Claude (`~/.claude/projects/`) no se sube por privacidad.

## Shell: alias y prompt

Se conserva el `~/.zshrc` de Kali; `link.sh` solo le añade la línea que carga `zsh/kali.zsh`. Los alias que dependen de un programa se activan solo si está instalado.

| Alias | Comando |
| --- | --- |
| `cat` | `batcat --style=plain --paging=never` |
| `ls`, `l` | `eza --group-directories-first` |
| `ll` | `eza -l --group-directories-first --git` |
| `la` | `eza -la --group-directories-first --git` |
| `tree` | `eza -T` |
| `icat` | `kitten icat`: muestra imágenes en kitty |
| `gs` / `ga` / `gc` | `git status` / `add` / `commit` |
| `gp` / `gl` / `gd` | `git push` / `pull` / `diff` |

Para usar el programa original una vez, poner `\` delante: `\cat archivo`.

**Problema conocido (2026-12-29):** en Kali, `zsh/mathfunc` no carga porque el paquete de zsh pide glibc 2.44 y la disponible es 2.43. Starship lo usa y daba error al abrir la terminal; `zsh/kali.zsh` lo evita. Cuando `zmodload zsh/mathfunc` funcione, ese bloque ya no hace falta.

## Atajos de teclado

### Shell

| Atajo | Acción |
| --- | --- |
| Ctrl+R | Buscar en el historial (fzf) |
| Ctrl+T | Buscar un archivo (fzf) |
| Alt+C | Entrar en una carpeta (fzf) |
| Ctrl+P | Comando anterior. En Kali cambiaba el prompt; se quitó porque choca con Starship |

### kitty

| Atajo | Acción |
| --- | --- |
| Ctrl+C | Copia si hay texto seleccionado; si no, interrumpe |
| Ctrl+V | Pegar |
| Ctrl+Shift+T | Pestaña nueva en la misma carpeta |
| Ctrl+Shift+R / D | Dividir a la derecha / abajo |
| Ctrl+Shift+W | Cerrar la división |
| Ctrl+Shift+Z | Ampliar la división o volver |
| Ctrl+Tab, Ctrl+Shift+→ | Pestaña siguiente |
| Ctrl+Shift+Tab, Ctrl+Shift+← | Pestaña anterior |
| Alt+1 … 9 | Ir a esa pestaña |
| Alt+flechas | Moverse entre divisiones |

Seleccionar texto ya lo copia. Al abrirse, `kitty/inicio.session` crea 4 pestañas: Claude y tres terminales.

Alacritty usa los mismos atajos para pestañas y divisiones, a través de tmux.

### Xfce

Son los de Kali, sin cambios. Los más útiles:

| Atajo | Acción |
| --- | --- |
| Super+T, Ctrl+Alt+T | Terminal |
| Super+E | Archivos |
| Super+W | Navegador |
| Super+R, Alt+F2 | Ejecutar |
| Super+L | Bloquear |
| Ctrl+Esc | Menú |
| Shift+Impr | Capturar una zona |
| Ctrl+Shift+Impr | Capturar una zona al portapapeles |

## Escritorio Xfce

`xfce/aplicar.sh` pone el tema Kali-Green-Dark, los iconos Flat-Remix-Green-Dark, la letra Hack y quita la suspensión por inactividad. El acento es `#00ff66` sobre `#0d0f12`.

El panel sale en la pantalla principal y tiene accesos a Notion y kitty. Se restaura así:

```bash
cp -r ~/.config/xfce4 ~/.config/xfce4.bak
xfce4-panel --quit; pkill -u "$USER" xfconfd
cp ~/dotfiles/xfce/xfce4-panel.xml ~/.config/xfce4/xfconf/xfce-perchannel-xml/
cp -r ~/dotfiles/xfce/panel/launcher-* ~/.config/xfce4/panel/
xfce4-panel &
```

El panel no se enlaza porque Xfce reescribe esos archivos. Esta restauración aún no se ha probado en una máquina nueva.

### Fondos de pantalla

Los de `wallpapers/` vienen de la rama `bspwm`. `install.sh` los copia junto a los de Kali; para copiar solo los fondos:

```bash
sudo install -m644 ~/dotfiles/wallpapers/* /usr/share/backgrounds/kali-16x9/
```

Se cambian con clic derecho en el escritorio → Ajustes del escritorio, carpeta `kali-16x9`.

## Pantalla y suspensión

- **`bin/monitor-principal.sh`**: con la tapa cerrada usa solo `HDMI-1`; abierta, añade la del portátil a la derecha; sin monitor, enciende la del portátil. Se lanza al iniciar sesión.
- **`bin/no-suspender.sh`** (con sudo): ignora la tapa en `/etc/systemd/logind.conf.d/50-tapa-cerrada.conf`, bloquea la suspensión y la hibernación, y apaga el equipo con batería crítica. Se deshace con `sudo no-suspender.sh --deshacer`.

## Desbloqueo del disco con el TPM

> Estado: script preparado, **aún no ejecutado**. Ver [Pendiente](#pendiente).

**Para qué sirve.** El disco está cifrado y el arranque se detiene a pedir la clave. Si el portátil se reinicia estando lejos, no arranca nada más, tampoco Tailscale ni SSH. Con `bin/disco-tpm.sh`, el disco se abre solo y esos servicios pueden arrancar sin nadie delante (SSH está todavía sin activar).

Wake-on-LAN no lo resuelve: el equipo solo usa WiFi, esa WiFi solo lo despertaría de la suspensión, y la suspensión está bloqueada.

**Cómo funciona.** El TPM 2.0 es un chip que guarda claves. El programa `clevis` añade al disco una segunda clave que el chip solo entrega si no ha cambiado el estado de Secure Boot (es el registro PCR 7, banco sha256). La contraseña de siempre sigue valiendo: si el TPM falla, el arranque la pide.

### Riesgos

- **Si roban el portátil entero, el disco se abre sin la clave.** Secure Boot está desactivado, así que nada impide arrancar otro sistema o modificar el arranque para llegar a los datos. Solo protege bien si se llevan el disco sin el portátil.
- Un cambio en la BIOS o en Secure Boot puede hacer que vuelva a pedir la contraseña. No la olvides.
- El script guarda en `/root/luks-cabecera-FECHA.img` una copia de la cabecera del disco, que sirve para repararlo si se daña. Es privada: **no se sube nunca a este repositorio**.

### Configurar

Hace falta internet, un disco LUKS2 y un TPM 2.0; el script comprueba estos dos últimos.

```bash
sudo ~/.local/bin/disco-tpm.sh
```

1. Copia la cabecera del disco en `/root`.
2. Instala `clevis-luks`, `clevis-tpm2` y `clevis-initramfs` con apt. Por eso no están en `packages.txt`.
3. Guarda la clave en el TPM y prueba que abre el disco. Aquí pide la contraseña **actual del disco**, la del arranque.
4. Regenera el arranque del kernel en uso. Los demás kernels instalados no se tocan y siguen pidiendo la contraseña.

### Comprobar

```bash
sudo ~/.local/bin/disco-tpm.sh --estado   # "Ranura N: el TPM abre /dev/..."
```

La prueba definitiva es reiniciar **estando delante**. Debería llegar a la pantalla de inicio de sesión sin pedir la clave del disco. La contraseña del usuario se sigue pidiendo ahí.

### Deshacer

```bash
sudo ~/.local/bin/disco-tpm.sh --deshacer
sudo ~/.local/bin/disco-tpm.sh --estado   # "Sin configurar"
```

Hay que responder `y` cuando pida confirmación y, si la pide, escribir la contraseña del disco. Si se responde otra cosa no se borra nada, aunque el script diga "Hecho"; por eso conviene mirar `--estado`. Los paquetes de clevis y la copia de la cabecera se quedan.

Si vuelve a pedir la contraseña tras cambiar la BIOS o Secure Boot, usa `--deshacer` y ejecuta el script otra vez sin opciones.

## Pendiente

- [ ] Ejecutar `disco-tpm.sh` y comprobar un reinicio estando delante.
- [ ] Copiar los 19 fondos a `/usr/share/backgrounds/kali-16x9` con la orden de [Fondos de pantalla](#fondos-de-pantalla).
- [ ] Probar `install.sh` completo: nunca se ha ejecutado entero en esta máquina. ufw, seclists, bat, eza y fzf ya están instalados con apt.
- [ ] SSH desde el Mac, solo con clave y por Tailscale.
- [ ] RustDesk por Tailscale.
- [ ] Activar ufw **después** de comprobar el acceso remoto; permitir la entrada solo por `tailscale0`.
- [ ] VPN de TryHackMe y Hack The Box, y reescribir `vpn.sh` y `new.sh` de la rama `bspwm`. Los antiguos no valen: uno mata procesos con `kill -9` y el otro borra las reglas de ufw.
- [ ] Máquinas virtuales Windows con KVM y virt-manager.
- [ ] BIOS: ver si existe "Restore on AC Power Loss".
- [ ] Comprobar tras un reinicio que el monitor y el panel salen bien.
