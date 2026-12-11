# ~/.config/shell/aliases.sh
# Part of https://github.com/rezas44/fedora-45-kde-setup (MIT License) · written with Claude Code
# Shared aliases, read by bash (~/.bashrc.d/90-tools.sh) AND fish (conf.d/10-aliases.fish).
#
# Rules that keep this file valid in both shells:
#   - only plain  alias name='command args'  lines and comments
#   - single quotes outside; no backticks, no $VAR, no if/[ ]/&&, no functions
# Check after editing:  bash -n aliases.sh && fish -n aliases.sh
# Skip an alias once:   command ls   (both shells; \ls works in bash only)

# Listing (eza). --icons=auto shows icons only in a terminal, never in pipes.
alias ls='eza --icons=auto --group-directories-first'
alias ll='eza -l --icons=auto --group-directories-first'
alias la='eza -la --icons=auto --group-directories-first'
alias lt='eza --tree --level=2 --icons=auto --group-directories-first'
alias l.='eza -d --icons=auto --group-directories-first .*'

# Reading files. bat prints plain text when piped, like cat.
# Line numbers and a grid show in the terminal; add --style=plain for colours only.
# Use `command cat` (or \cat in bash) to get the real cat.
alias cat='bat --paging=never'

# Moving up
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# Fedora packages
alias update='sudo dnf upgrade --refresh'
alias cleanup='sudo dnf autoremove'   # removes unneeded dependencies: read the list before confirming
alias rip='rpm -qa --last | head -n 30'
alias big='rpm -qa --qf "%{SIZE}\t%{NAME}\n" | sort -n | tail -n 20 | numfmt --field=1 --to=iec'

# System health
alias jctl='journalctl -p 3 -xb'
alias failed='systemctl --failed'
alias ports='ss -tulpn'
alias psmem='ps aux --sort=-%mem | head -n 15'

# Tools
alias ff='fastfetch'
