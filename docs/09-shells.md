# 🐚 09 Shells

🏠 [README](../README.md) · ⬅️ Previous: [🔒 08 SELinux](08-selinux.md) · Next: [🐍 10 Python with uv](10-python-uv.md) ➡️

Requires a finished [02 Updates and firmware](02-update-firmware.md). The files this chapter copies live in [`dotfiles/`](../dotfiles/).

## 🎯 What

Make fish your everyday shell in Konsole, give bash a better setup as the fallback, and share one prompt (Starship), one alias file and a small set of modern command-line tools between them.

## 💡 Why

- **fish** gives you suggestions from your history as you type, syntax colours and good tab completion with no setup. You use it only inside Konsole: your login shell stays bash, so scripts, `sudo`, TTY logins and anything that reads `$SHELL` behave exactly as before.
- **bash** stays the fallback (other terminals, TTYs, rescue). A few lines make its history and completion much nicer.
- **One of everything shared**: one prompt file and one alias file serve both shells, so they look and behave alike and you only edit one place.
- The design borrows from the CachyOS fish and zsh configs, trimmed to what is useful on Fedora: Arch-specific helpers are replaced with `dnf` and `rpm` ones, and nothing runs at startup that you didn't ask for.

What you get:

| Feature | Tool |
| --- | --- |
| Clean prompt with folder, git branch and status, Python venv, command duration, error code | Starship |
| Suggestions as you type, syntax colours | fish (built in) |
| Fuzzy search of history, files, git log and status | fzf (+ the fzf.fish plugin in fish) |
| Jump to folders you use often: `z proj` | zoxide |
| `ls` with icons, git-aware long listing, tree view | eza |
| `cat` and `man` with syntax colours | bat |
| Fast search in files / for files | ripgrep (`rg`) / fd |
| Short, example-based help pages | tldr |
| Readable, coloured `git diff` | git-delta |
| System summary / resource monitor | fastfetch / btop |
| Auto-closed brackets and quotes, `!!` and `...` expansion in fish | autopair.fish, puffer-fish |
| A desktop notification when a long command finishes | Konsole (built in) |

The files, and where they go:

| In this repo | Copied to | Read by |
| --- | --- | --- |
| `dotfiles/shell/aliases.sh` | `~/.config/shell/aliases.sh` | bash and fish |
| `dotfiles/starship.toml` | `~/.config/starship.toml` | bash and fish |
| `dotfiles/bashrc.d/10-settings.sh` | `~/.bashrc.d/` | bash: history, options, environment |
| `dotfiles/bashrc.d/90-tools.sh` | `~/.bashrc.d/` | bash: aliases, fzf, zoxide, Starship |
| `dotfiles/inputrc` | `~/.inputrc` | bash: completion and Up/Down search |
| `dotfiles/fish/conf.d/00-env.fish` | `~/.config/fish/conf.d/` | fish: greeting, PATH, environment |
| `dotfiles/fish/conf.d/10-aliases.fish` | `~/.config/fish/conf.d/` | fish: shared aliases, abbreviations |
| `dotfiles/fish/conf.d/90-tools.fish` | `~/.config/fish/conf.d/` | fish: zoxide, fzf.fish options, Starship |
| `dotfiles/fish/fish_plugins` | `~/.config/fish/` | Fisher's plugin list |

Fedora's own `~/.bashrc` is not edited: it already loads every file in `~/.bashrc.d/`.

## 🔧 Steps

> [!NOTE]
> Every step starts with a read-only check and is safe to re-run. If the check shows the step is already done, skip the change.

### 1. Install the tools

Shows which tools are already installed. On a fresh Fedora KDE most say "is not installed"; `bash-completion` is already there (Fedora loads it for you, so nothing more is needed for it). **[🧪 tested]**

```console
$ rpm -q fish eza bat fzf zoxide ripgrep fd-find tldr git-delta fastfetch btop git bash-completion
```

Installs them all from Fedora's own repos. `git` is included because Starship, fzf.fish and delta use it and it is not installed by default on Fedora KDE. Re-running only says "already installed". **[📖 docs-verified]**

```console
$ sudo dnf install fish eza bat fzf zoxide ripgrep fd-find tldr git-delta fastfetch btop git
```

Some package names differ from the commands: `fd-find` gives `fd`, `ripgrep` gives `rg`, `git-delta` gives `delta`.

Downloads the tldr pages once (they are cached in `~/.cache/tldr` and refreshed weekly when you use `tldr`). Needs the network. **[📖 docs-verified]**

```console
$ tldr --update
```

> [!NOTE]
> Do not run `chsh`. fish becomes your shell in Konsole through a profile in step 6; bash stays your login shell.

### 2. Starship prompt (COPR)

Starship is not in Fedora's repos, so it comes from the COPR `atim/starship` (next in this guide's order after dnf). COPR is a third-party build service: the packages are built by the COPR owner, not by Fedora. It also lags upstream: it ships Starship 1.24.2 (a Fedora 44 build, published for 45) while upstream is at 1.28. Everything in this chapter works with 1.24.

Shows whether Starship is installed and whether the COPR is enabled. No output from both means you need the next commands. **[🧪 tested]**

```console
$ command -v starship
$ dnf copr list
```

Enables the COPR (adds a repo file under `/etc/yum.repos.d/`), then installs Starship. dnf asks you to trust the COPR's signing key on the first install. **[📖 docs-verified]**

```console
$ sudo dnf copr enable atim/starship
$ sudo dnf install starship
```

Prints the installed version. **[📖 docs-verified]**

```console
$ starship --version
```

<details>
<summary>Want the latest Starship instead?</summary>

Starship's own install script puts the newest release in `/usr/local/bin`. It is not managed by dnf, so you update it by running the script again. Use it only if you need a feature newer than 1.24, and do not mix it with the COPR package: pick one. **[📖 docs-verified]**

```console
$ curl -sS https://starship.rs/install.sh | sh
```

Undo: `sudo rm /usr/local/bin/starship`.

</details>

### 3. Fonts: one Nerd Font for the terminal

Starship and eza draw small icons (git branch, folders, file types). They need a **Nerd Font** in Konsole, otherwise you see empty boxes. One family is enough. This guide uses **JetBrainsMono Nerd Font**, plus **Symbols Nerd Font**, which fontconfig uses as a fallback for any icon another font lacks.

Lists the Nerd Font families you have and the size of your personal font folder. The author's machine shows 42 families and 5.2 GB. **[🧪 tested]**

```console
$ fc-list : family | grep -i 'nerd font' | cut -d, -f1 | sed -E 's/ Nerd Font( Mono| Propo)?$//' | sort -u
$ du -sh ~/.local/share/fonts
```

Shows whether JetBrainsMono Nerd Font is installed. It is not packaged in Fedora's repos; nerdfonts.com is the upstream release. Expect lines starting with `JetBrainsMono Nerd Font` and `JetBrainsMono Nerd Font Mono`. If there are none, download `JetBrainsMono.zip` and `NerdFontsSymbolsOnly.zip` from https://www.nerdfonts.com/font-downloads and unzip the `.ttf` files into `~/.local/share/fonts/nerd/`, then skip to `fc-cache` below. **[🧪 tested]**

```console
$ fc-list : family | grep '^JetBrainsMono Nerd Font' | sort -u
```

**Optional: trim the rest.** Only if you have many families you don't use. The method never deletes anything: it moves the whole font folder aside, then copies back the two families you keep.

> [!WARNING]
> Other apps (Kate, VSCodium, System Settings → Text & Fonts) may be set to a font you are about to move aside. They fall back to a default font; change their setting, or copy that family back the same way.

Checks that no earlier backup is in the way. Expect `No such file or directory`; if the folder exists, you already did this step. **[🧪 tested]**

```console
$ ls -d ~/fonts-backup/fonts
```

Moves your font folder to `~/fonts-backup/fonts`, makes a fresh one, and copies back JetBrainsMono Nerd Font (normal and Mono, 16 files each) and Symbols Nerd Font (2 files), wherever they are in the old folder. About 84 MB instead of gigabytes. **[📖 docs-verified]**

```console
$ mkdir -p ~/fonts-backup
$ mv ~/.local/share/fonts ~/fonts-backup/fonts
$ mkdir -p ~/.local/share/fonts/nerd
$ find ~/fonts-backup/fonts \( -name 'JetBrainsMonoNerdFont_*.ttf' -o -name 'JetBrainsMonoNerdFontMono_*.ttf' -o -name 'SymbolsNerdFont*.ttf' \) -exec cp -t ~/.local/share/fonts/nerd/ {} +
```

Rebuilds the font cache so apps see the change, then checks the result: expect 34 files and the two JetBrainsMono families. **[📖 docs-verified]**

```console
$ fc-cache -f
$ ls ~/.local/share/fonts/nerd | wc -l
$ fc-list : family | grep -i 'nerd font' | cut -d, -f1 | sort -u
```

Log out and back in so every running app picks up the change. When you are happy after a few days, delete the backup with `rm -rf ~/fonts-backup`. Undo before that: `rm -rf ~/.local/share/fonts && mv ~/fonts-backup/fonts ~/.local/share/fonts && fc-cache -f`.

> [!TIP]
> Plain **JetBrainsMono Nerd Font** looks best in Konsole. If icons ever overlap the next letter, switch Konsole to **JetBrainsMono Nerd Font Mono**, whose icons are exactly one cell wide.

### 4. Copy the dotfiles

Shows what already exists. On a fresh install every line says `No such file or directory`. Anything that exists will be overwritten by the copy below, so back it up first. **[🧪 tested]**

```console
$ ls -ld ~/.inputrc ~/.bashrc.d ~/.config/shell ~/.config/fish ~/.config/starship.toml
```

Confirms your `~/.bashrc` loads `~/.bashrc.d/` (Fedora's default does). Expect a line with `for rc in ~/.bashrc.d/*`. **[🧪 tested]**

```console
$ grep -n 'bashrc.d' ~/.bashrc
```

Backs up an existing `~/.inputrc` and `~/.config/starship.toml` (does nothing if they don't exist). Keep backups out of `~/.bashrc.d/`: bash loads every file in that folder, whatever its name. **[📖 docs-verified]**

```console
$ [ -e ~/.inputrc ] && cp ~/.inputrc ~/.inputrc.bak
$ [ -e ~/.config/starship.toml ] && cp ~/.config/starship.toml ~/.config/starship.toml.bak
```

Go to the folder where you cloned or downloaded this repository (change the path to yours). **[📖 docs-verified]**

```console
$ cd ~/Projects/fedora-45-kde-setup
```

Copies each file to its place. `install -Dm644` creates missing folders and makes the copy readable but not executable. Re-running copies the files again, which is also how you update them later. **[📖 docs-verified]**

```console
$ install -Dm644 dotfiles/shell/aliases.sh ~/.config/shell/aliases.sh
$ install -Dm644 dotfiles/starship.toml ~/.config/starship.toml
$ install -Dm644 dotfiles/inputrc ~/.inputrc
$ install -Dm644 -t ~/.bashrc.d dotfiles/bashrc.d/10-settings.sh dotfiles/bashrc.d/90-tools.sh
$ install -Dm644 -t ~/.config/fish/conf.d dotfiles/fish/conf.d/00-env.fish dotfiles/fish/conf.d/10-aliases.fish dotfiles/fish/conf.d/90-tools.fish
$ install -Dm644 dotfiles/fish/fish_plugins ~/.config/fish/fish_plugins
```

Open a new Konsole tab: bash now shows the Starship prompt, and `ll` lists files with icons.

> [!NOTE]
> Aliases are not used in scripts, and you can skip one by hand: `command cat file` runs the real `cat` in both shells (`\cat file` also works, in bash only). When you pipe or redirect it, `bat` prints plain text like `cat` anyway.

<details>
<summary>What the files do, in short</summary>

- `aliases.sh`: `ls`/`ll`/`la`/`lt`/`l.` via eza, `cat` via bat, `..`/`...`/`....`, and Fedora helpers: `update` (full upgrade), `cleanup` (remove unneeded packages), `rip` (30 newest packages), `big` (20 largest packages), `jctl` (errors this boot), `failed` (failed services), `ports` (listening ports), `psmem` (top memory users), `ff` (fastfetch). It holds only plain `alias` lines so bash and fish can both read it; the header explains the rules. There is no `grep` alias: Fedora already colours `grep`.
- `10-settings.sh`: 50 000 lines of timestamped history without duplicates, saved after every command so no tab loses it; `autocd` (type a folder name to enter it), typo fixing for `cd`, `**` for recursive globs; `MANPAGER` through bat; fzf defaults using `fd`. It does not repeat what Fedora's `/etc/bashrc` and `/etc/profile.d/` already set (`histappend`, `checkwinsize`, completion, `EDITOR=nano`).
- `90-tools.sh`: loads the aliases, then fzf, zoxide and Starship (last), each only if installed.
- `inputrc`: starts with `$include /etc/inputrc` so Fedora's defaults stay; case-insensitive completion that lists all matches at once, coloured by file type; Up/Down search history for what you have typed so far.
- `00-env.fish`: no greeting, `~/.local/bin` in `PATH`, the same environment as bash. Uncomment one line for a fastfetch greeting.
- `10-aliases.fish`: the shared aliases, then fish **abbreviations**, which expand to the full command as you type (so history shows the real command): `gs ga gc gp gl gd gco` (git), `dnfi dnfs dnfr` (dnf install/search/remove), `scs scr sce scu` (systemctl status/restart/enable --now/--user).
- `90-tools.fish`: zoxide, fzf.fish options (show hidden files, diff preview through delta), then Starship (last). It does not use `fzf --fish`, which would clash with fzf.fish.

</details>

### 5. Fish plugins with Fisher

Fisher is a small plugin manager for fish. It reads `~/.config/fish/fish_plugins`, which you copied in step 4, and installs: Fisher itself, **autopair.fish** (closes brackets and quotes), **puffer-fish** (`!!` = last command, `!$` = its last argument, `...` → `../..`) and **fzf.fish** (fuzzy search keys, see the cheat sheet).

Starts fish in the current tab. The commands below run inside fish; `exit` returns to bash. **[📖 docs-verified]**

```console
$ fish
```

Shows whether Fisher is already installed. `fisher list` printing the four plugins means you can skip this step. **[📖 docs-verified]**

```fish
type -q fisher; and fisher list
```

Downloads Fisher and installs it. Fisher and these plugins are not packaged in Fedora or COPR. Because `fish_plugins` already exists, the same command installs every plugin listed in it. This is Fisher's official one-liner; it runs code from GitHub, so you can read https://github.com/jorgebucaran/fisher first. **[📖 docs-verified]**

```fish
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher
```

Lists the installed plugins. Expect the four lines from `fish_plugins`. **[📖 docs-verified]**

```console
$ fisher list
```

Later, `fisher update` updates all plugins and makes the installed set match `fish_plugins` (add or remove a line, then run it).

> [!NOTE]
> autopair.fish and puffer-fish don't state fish 4 support in their READMEs. If one misbehaves, delete its line from `~/.config/fish/fish_plugins` and run `fisher update` to remove it.

### 6. Konsole: a fish profile and finished-command notifications

A Konsole profile can start any program instead of your login shell. This makes fish the shell for every new Konsole tab, and only there. **[📖 docs-verified]**

1. In Konsole: **Settings → Manage Profiles… → New…**
2. **General** page: name it `Fish`. **Command:** `/usr/bin/fish`. Tick **Default profile**.
3. **Appearance** page: under **Font**, press **Choose…**, pick **JetBrainsMono Nerd Font**, size 11 (or what you like), **OK**.
4. **OK** to save, then open a new tab.

If your Konsole has no **Default profile** box, select `Fish` in the profile list and press **Set as Default**.

In the new tab, prints the fish version (proving the tab runs fish) and your login shell, which should still be `/bin/bash`. **[📖 docs-verified]**

```console
$ echo $FISH_VERSION
$ getent passwd $USER | cut -d: -f7
```

**Notify when a long command finishes.** Konsole watches the command running in a tab and shows a desktop notification when it ends. This replaces fish plugins such as `done`, which cannot see window focus on Plasma Wayland. Start the long command, then in that tab choose **View → Monitor for Process Finishing**. The setting is per tab; you get the notification even while working in another window. **[📖 docs-verified]**

The notifications are named "Process finished in Monitored Session" and can be changed (sound, popup) under **Settings → Configure Notifications…** in Konsole.

<details>
<summary>Advanced: the profile file</summary>

Konsole saves the profile as `~/.local/share/konsole/Fish.profile` and the default in `~/.config/konsolerc`. Create the profile in the GUI once and compare; the keys look like this. The `Font=` value is a Qt font description (family, size, then style fields) and is best left to the GUI.

```ini
# ~/.local/share/konsole/Fish.profile
[General]
Name=Fish
Command=/usr/bin/fish
Parent=FALLBACK/

[Appearance]
Font=JetBrainsMono Nerd Font,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1

# ~/.config/konsolerc
[Desktop Entry]
DefaultProfile=Fish.profile
```

Other terminals, Dolphin's terminal panel and TTYs keep starting bash. To get fish there too, set their command the same way.

</details>

### 7. git-delta for diffs

Shows git's current pager settings. No output means nothing is set yet. **[📖 docs-verified]**

```console
$ git config --global --get-regexp '^(core\.pager|interactive\.difffilter|delta\.)'
```

Makes `git diff`, `git log -p` and `git show` use delta, and colours the diff in `git add -p` too. These write to `~/.gitconfig`; re-running sets the same values again. **[📖 docs-verified]**

```console
$ git config --global core.pager delta
$ git config --global interactive.diffFilter 'delta --color-only'
```

Optional: `n` and `N` jump between files in a long diff, and line numbers are shown. **[📖 docs-verified]**

```console
$ git config --global delta.navigate true
$ git config --global delta.line-numbers true
```

Run the first command of this step again: it should list the values you set.

## ✅ Verify

Run these from fish or bash; each command line works in both.

Syntax check of the bash files. No output means no errors. **[📖 docs-verified]**

```console
$ bash -n ~/.bashrc.d/10-settings.sh
$ bash -n ~/.bashrc.d/90-tools.sh
$ bash -n ~/.config/shell/aliases.sh
```

Syntax check of the fish files, including the shared alias file. No output means no errors. **[📖 docs-verified]**

```console
$ fish -n ~/.config/fish/conf.d/00-env.fish
$ fish -n ~/.config/fish/conf.d/10-aliases.fish
$ fish -n ~/.config/fish/conf.d/90-tools.fish
$ fish -n ~/.config/shell/aliases.sh
```

fish can read the shared aliases. Expect `18`. **[📖 docs-verified]**

```console
$ fish -c 'source ~/.config/shell/aliases.sh; alias | wc -l'
```

Starship can parse its config. Expect no `[WARN]` or error lines. **[📖 docs-verified]**

```console
$ STARSHIP_CONFIG=~/.config/starship.toml starship print-config >/dev/null
```

`ll` resolves to eza, the four plugins are listed, and git prints `delta`. **[📖 docs-verified]**

```console
$ type ll
$ fish -c 'fisher list'
$ git config --global core.pager
```

**Measure startup time.** Starts each shell as it would open in a new tab and exits at once; look at `real`. Run each a few times: the first run is slower while files are cached. On the author's X1 Carbon Gen 8 (average of 10 runs): stock Fedora bash about 100 ms, bash with these dotfiles about 140 ms, fish with these dotfiles about 35 ms. Expect the same ballpark; single runs vary by tens of milliseconds. If a shell is far slower, comment out lines in its `90-tools` file one at a time to find the cause. **[🧪 tested]**

```console
$ time bash -i -c exit
$ time fish -i -c exit
```

For an exact comparison, `hyperfine` (in Fedora's repos: `sudo dnf install hyperfine`) runs each one many times. **[📖 docs-verified]**

```console
$ hyperfine --warmup 3 'bash -i -c exit' 'fish -i -c exit'
```

## ⏪ Undo

Use only the parts you want to undo. **[📖 docs-verified]**

Konsole: **Settings → Manage Profiles…**, select your previous profile, **Set as Default**, then select `Fish` and **Delete Profile**.

Removes the copied files and restores your old `~/.inputrc` and `starship.toml` if you made backups. `~/.config/fish` also holds the plugins and fish's own saved settings; remove it only if you want fish fully reset.

```console
$ rm ~/.bashrc.d/10-settings.sh ~/.bashrc.d/90-tools.sh ~/.config/shell/aliases.sh ~/.config/starship.toml ~/.inputrc
$ [ -e ~/.inputrc.bak ] && mv ~/.inputrc.bak ~/.inputrc
$ [ -e ~/.config/starship.toml.bak ] && mv ~/.config/starship.toml.bak ~/.config/starship.toml
$ rm -r ~/.config/fish
```

Removes the delta settings from `~/.gitconfig`.

```console
$ git config --global --unset core.pager
$ git config --global --unset interactive.diffFilter
$ git config --global --remove-section delta
```

Removes Starship and its COPR.

```console
$ sudo dnf remove starship
$ sudo dnf copr remove atim/starship
```

Removes the tools. Leave out any package you had before this chapter (`bat` and `git` are often already installed). Fonts: see the undo line at the end of step 3.

```console
$ sudo dnf remove fish eza fzf zoxide ripgrep fd-find tldr git-delta fastfetch btop
```

## 📋 Cheat sheet

| Task | fish | bash |
|---|---|---|
| Accept the grey suggestion / one word of it | `→` or `Ctrl+F` / `Alt+→` | not available |
| Search history (fuzzy) | `Ctrl+R` | `Ctrl+R` |
| History starting with what you typed | `↑` / `↓` | `↑` / `↓` |
| Find a file and insert its path | `Ctrl+Alt+F` | `Ctrl+T` |
| Fuzzy-pick a folder and go there | `zi` | `Alt+C` or `zi` |
| Jump to a folder you have visited | `z proj` | `z proj` |
| Search git log / git status / processes / variables | `Ctrl+Alt+L` / `Ctrl+Alt+S` / `Ctrl+Alt+P` / `Ctrl+V` | not available |
| Last command / its last argument | `!!` / `!$` | `!!` / `!$` |
| Go up two folders | `...` | `...` |
| Put `sudo` in front of the line | `Alt+S` | not available |
| Man page for the command you are typing | `Alt+H` | not available |
| git status / commit / push / log | `gs` / `gc` / `gp` / `gl` (expand on Space) | `git …` |
| dnf install / search / remove | `dnfi` / `dnfs` / `dnfr` | `sudo dnf …` |
| Upgrade everything / remove unneeded packages | `update` / `cleanup` | `update` / `cleanup` |
| Errors this boot / failed services / listening ports | `jctl` / `failed` / `ports` | same |
| Newest / largest packages / top memory users | `rip` / `big` / `psmem` | same |
| Quick help with examples | `tldr tar` | `tldr tar` |
| Run the real command, not the alias | `command cat file` | `\cat file` |
| Notify when this tab's command ends | Konsole: **View → Monitor for Process Finishing** | same |

If a `Ctrl+Alt` key does nothing, a Plasma shortcut may have taken it: check **System Settings → Keyboard → Shortcuts**. fzf.fish can move its keys with `fzf_configure_bindings` (see its README).

## 📚 Sources

- fish documentation (interactive use, `alias`, `abbr`, `fish_add_path`): https://fishshell.com/docs/current/
- Fisher: https://github.com/jorgebucaran/fisher
- fzf.fish: https://github.com/PatrickF1/fzf.fish ; autopair.fish: https://github.com/jorgebucaran/autopair.fish ; puffer-fish: https://github.com/nickeb96/puffer-fish
- Starship install, configuration and right-prompt limits: https://starship.rs/guide/ , https://starship.rs/config/ , https://starship.rs/advanced-config/
- Starship COPR: https://copr.fedorainfracloud.org/coprs/atim/starship/ ; `man dnf5-copr`
- fzf (shell integration, `fzf --bash`): https://github.com/junegunn/fzf
- zoxide: https://github.com/ajeetdsouza/zoxide ; eza: https://github.com/eza-community/eza ; bat (`MANPAGER`): https://github.com/sharkdp/bat ; fd: https://github.com/sharkdp/fd ; ripgrep: https://github.com/BurntSushi/ripgrep
- tldr Python client (Fedora's `tldr`): https://github.com/tldr-pages/tldr-python-client
- git-delta: https://github.com/dandavison/delta
- Bash history: https://www.gnu.org/software/bash/manual/html_node/Bash-History-Facilities.html ; Readline (`inputrc`): https://tiswww.case.edu/php/chet/readline/readline.html
- Konsole handbook (profiles, monitoring): https://docs.kde.org/stable_kf6/en/konsole/konsole/
- Nerd Fonts: https://www.nerdfonts.com/ ; fontconfig (`fc-cache`, `fc-list`): https://www.freedesktop.org/software/fontconfig/fontconfig-user.html
- hyperfine: https://github.com/sharkdp/hyperfine

🏠 [README](../README.md) · ⬅️ Previous: [🔒 08 SELinux](08-selinux.md) · Next: [🐍 10 Python with uv](10-python-uv.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
