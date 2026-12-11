# ~/.bashrc.d/90-tools.sh
# Part of https://github.com/rezas44/fedora-45-kde-setup (MIT License) · written with Claude Code
# Aliases and tool hooks for interactive bash. Each tool is skipped if it isn't installed.

case $- in *i*) ;; *) return ;; esac

# Shared aliases (the same file fish reads)
if [ -r ~/.config/shell/aliases.sh ]; then
    . ~/.config/shell/aliases.sh
fi
# Drop aliases whose tool is missing (fresh install, toolbox/distrobox sharing this HOME)
command -v eza >/dev/null || unalias ls ll la lt l. 2>/dev/null
command -v bat >/dev/null || unalias cat 2>/dev/null

# fzf: Ctrl+R history, Ctrl+T files, Alt+C folders, **<Tab> completion
if command -v fzf >/dev/null; then
    eval "$(fzf --bash)"
fi

# zoxide: z <part of a folder name>, zi to pick from a list
if command -v zoxide >/dev/null; then
    eval "$(zoxide init bash)"
fi

# Starship prompt: keep this last
if command -v starship >/dev/null; then
    eval "$(starship init bash)"
fi
