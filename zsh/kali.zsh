# Configuración propia de zsh. La carga ~/.zshrc (el de Kali, sin más cambios).

# Programas del usuario (claude, starship y scripts de bin/)
typeset -U path
path=("$HOME/.local/bin" $path)

# En Debian y Kali, bat se llama batcat
(( $+commands[batcat] )) && alias cat='batcat --style=plain --paging=never'
if (( $+commands[eza] )); then
    alias ls='eza --group-directories-first'
    alias ll='eza -l --group-directories-first --git'
    alias la='eza -la --group-directories-first --git'
    alias l='eza --group-directories-first'
    alias tree='eza -T'
fi

# Imágenes dentro de kitty
(( $+commands[kitten] )) && alias icat='kitten icat'

# Git
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git pull'
alias gd='git diff'

# fzf: Ctrl+R historial, Ctrl+T archivos, Alt+C carpetas
(( $+commands[fzf] )) && source <(fzf --zsh)

# Prompt
if (( $+commands[starship] )); then
    export STARSHIP_CONFIG="$HOME/dotfiles/zsh/starship.toml"
    export STARSHIP_LOG=error
    # Kali 2026-12: zsh/mathfunc no carga (zsh pide glibc 2.44 y hay 2.43).
    # Starship usa rint() e int(), así que se definen aquí si falta el módulo.
    if zmodload zsh/mathfunc 2>/dev/null; then
        eval "$(starship init zsh)"
    else
        _rint() { local -i n=$(( $1 + 0.5 )); (( n )); true }
        functions -M rint 1 1 _rint
        _int() { local -i n=$(( $1 )); (( n )); true }
        functions -M int 1 1 _int
        eval "${$(starship init zsh --print-full-init)//zmodload zsh\/mathfunc/true}"
    fi
    # Kali usa Ctrl+P para cambiar su prompt; con Starship lo rompería
    bindkey '^P' up-line-or-history
fi

# Ir a la carpeta de la máquina actual del laboratorio (ver bin/lab)
cdlab() { local d; d="$(lab ruta)" && cd "$d" }
