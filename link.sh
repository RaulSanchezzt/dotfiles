#!/bin/bash
# Enlaza estos dotfiles en $HOME. Se puede ejecutar varias veces.
# Si ya existe un archivo distinto, lo mueve antes a una copia de seguridad.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

link() {
    local src="$DOTFILES/$1" dst="$HOME/$2"
    if [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
        echo "ok       ~/$2"
        return
    fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mkdir -p "$BACKUP/$(dirname "$2")"
        mv "$dst" "$BACKUP/$2"
        echo "copia    ~/$2 -> $BACKUP/$2"
    fi
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    echo "enlazado ~/$2"
}

link .gitconfig                           .gitconfig
link kitty/kitty.conf                     .config/kitty/kitty.conf
link kitty/inicio.session                 .config/kitty/inicio.session
link autostart/monitor-principal.desktop  .config/autostart/monitor-principal.desktop
link applications/notion.desktop          .local/share/applications/notion.desktop
link alacritty/alacritty.toml             .config/alacritty/alacritty.toml
link tmux/tmux.conf                       .config/tmux/tmux.conf
link claude/CLAUDE.md                     .claude/CLAUDE.md
link claude/agents/repo.md                .claude/agents/repo.md
for f in "$DOTFILES"/bin/*; do
    link "bin/$(basename "$f")" ".local/bin/$(basename "$f")"
done

# writer lleva un enlace privado de Notion: se copia, no se enlaza
if [ ! -e "$HOME/.claude/agents/writer.md" ]; then
    cp "$DOTFILES/claude/agents/writer.md" "$HOME/.claude/agents/writer.md"
    echo "copiado  ~/.claude/agents/writer.md: cambia __NOTION_KALI_URL__ por el enlace de la página"
fi

# zsh: se mantiene el .zshrc de Kali y solo se añade esta línea
linea='[ -f ~/dotfiles/zsh/kali.zsh ] && source ~/dotfiles/zsh/kali.zsh'
if ! grep -qxF "$linea" "$HOME/.zshrc" 2>/dev/null; then
    printf '\n# Dotfiles\n%s\n' "$linea" >> "$HOME/.zshrc"
    echo "añadido  ~/.zshrc"
fi

# Comprobación de datos privados antes de cada commit
git -C "$DOTFILES" config core.hooksPath hooks
