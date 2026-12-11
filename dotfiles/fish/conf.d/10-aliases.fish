# ~/.config/fish/conf.d/10-aliases.fish
# Part of https://github.com/rezas44/fedora-45-kde-setup (MIT License) · written with Claude Code
# Shared aliases plus fish-only abbreviations.
# An abbreviation expands to the full command when you press Space or Enter,
# so you see (and your history stores) the real command.

if status is-interactive
    # Shared aliases (the same file bash reads)
    set -l shared_aliases ~/.config/shell/aliases.sh
    test -r $shared_aliases; and source $shared_aliases
    # Drop aliases whose tool is missing (fresh install, toolbox/distrobox sharing this HOME)
    type -q eza; or functions -e ls ll la lt l.
    type -q bat; or functions -e cat

    # git
    abbr --add gs git status
    abbr --add ga git add
    abbr --add gc git commit
    abbr --add gp git push
    abbr --add gl git log --oneline --graph --decorate
    abbr --add gd git diff
    abbr --add gco git checkout

    # dnf
    abbr --add dnfi sudo dnf install
    abbr --add dnfs dnf search
    abbr --add dnfr sudo dnf remove

    # systemd
    abbr --add scs systemctl status
    abbr --add scr sudo systemctl restart
    abbr --add sce sudo systemctl enable --now
    abbr --add scu systemctl --user
end
