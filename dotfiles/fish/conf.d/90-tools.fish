# ~/.config/fish/conf.d/90-tools.fish
# Part of https://github.com/rezas44/fedora-45-kde-setup (MIT License) · written with Claude Code
# Tool hooks for interactive fish. Each tool is skipped if it isn't installed.
# fzf key bindings come from the fzf.fish plugin (see fish_plugins),
# so "fzf --fish" is deliberately not used here: the two conflict.

if status is-interactive
    # zoxide: z <part of a folder name>, zi to pick from a list
    type -q zoxide; and zoxide init fish | source

    # fzf.fish settings (read by the plugin when you press its keys)
    set -g fzf_fd_opts --hidden --exclude .git
    type -q delta; and set -g fzf_diff_highlighter delta --paging=never --width=20

    # Starship prompt: keep this last
    type -q starship; and starship init fish | source
end
