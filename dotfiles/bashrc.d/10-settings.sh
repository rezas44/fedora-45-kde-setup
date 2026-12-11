# ~/.bashrc.d/10-settings.sh
# Part of https://github.com/rezas44/fedora-45-kde-setup (MIT License) · written with Claude Code
# History, shell options and environment for interactive bash.
#
# Fedora already does these, so they are not repeated here:
#   /etc/bashrc            histappend, checkwinsize, prompt, window-title PROMPT_COMMAND
#   /etc/profile.d/*.sh    bash-completion, coloured grep and ls, EDITOR=nano
#   bash itself            cmdhist (multi-line commands saved as one entry)

case $- in *i*) ;; *) return ;; esac

# History: big, timestamped, no duplicates, written after every command
# so other Konsole tabs and crashes don't lose it.
HISTSIZE=50000
HISTFILESIZE=100000
HISTCONTROL=ignoreboth:erasedups
HISTTIMEFORMAT='%F %T '
# Fedora makes PROMPT_COMMAND an array, so add an element (never +="...").
[[ " ${PROMPT_COMMAND[*]} " == *' history -a '* ]] || PROMPT_COMMAND+=('history -a')

# Shell options
#   autocd     type a folder name to cd into it
#   cdspell    fix small typos in cd arguments
#   dirspell   fix small typos in folder names during completion
#   globstar   ** matches files in all subfolders
shopt -s autocd cdspell dirspell globstar

# Environment
export MANPAGER="sh -c 'col -bx | bat -l man -p'"   # coloured man pages
export MANROFFOPT='-c'
# export BAT_THEME='Dracula'                         # list themes: bat --list-themes

export FZF_DEFAULT_OPTS='--height=50% --layout=reverse --border --cycle'
if command -v fd >/dev/null; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
fi
