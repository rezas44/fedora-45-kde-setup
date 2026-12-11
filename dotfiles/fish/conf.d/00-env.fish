# ~/.config/fish/conf.d/00-env.fish
# Part of https://github.com/rezas44/fedora-45-kde-setup (MIT License) · written with Claude Code
# Environment for fish. Mirrors ~/.bashrc.d/10-settings.sh.

# No greeting on new tabs. For a system summary instead, comment out the
# first line and uncomment the second.
set -g fish_greeting
# function fish_greeting; fastfetch; end

# Your own scripts (only added if the folder exists and isn't in PATH yet)
fish_add_path -g ~/.local/bin

# Environment
set -q EDITOR; or set -gx EDITOR nano
set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"   # coloured man pages
set -gx MANROFFOPT -c
# set -gx BAT_THEME Dracula                          # list themes: bat --list-themes

set -gx FZF_DEFAULT_OPTS '--height=50% --layout=reverse --border --cycle'
if type -q fd
    set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --exclude .git'
end
