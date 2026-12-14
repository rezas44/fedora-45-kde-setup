# 🐍 10 Python with uv

🏠 [README](../README.md) · ⬅️ Previous: [🐚 09 Shells](09-shells.md) · Next: [🛠️ 11 C++ and VSCodium](11-cpp-vscodium.md) ➡️

Requires a finished [02 Updates and firmware](02-update-firmware.md). The fish steps assume [09 Shells](09-shells.md), which puts `~/.local/bin` on fish's `PATH`.

## 🎯 What

Install **uv** from Fedora's repos and use it for everything Python you write or run yourself: Python versions, projects, scripts, virtual environments and command-line tools. One tool replaces `pip`, `venv`, `pipx` and `pyenv`.

## 💡 Why

> [!IMPORTANT]
> **The core rule.** Fedora's Python (`/usr/bin/python3`) belongs to the operating system: system tools and packages (fish, the installer, printer drivers, accessibility services and others) depend on it. Never run `sudo pip install` and never `pip install --user` into it. If the system needs a Python library, install it with dnf (`python3-*` packages). For anything you develop or run yourself, use uv.

- uv keeps each project's libraries in its own `.venv` folder, so nothing you install can break the system.
- uv can install other Python versions with one command (`uv python install`), so you are not tied to the one Fedora ships (Fedora 45 has Python 3.15, which is new: some compiled libraries may not have wheels for it yet).
- It is one fast program with one set of commands, instead of four tools to learn.
- uv is in Fedora's repos, so dnf installs and updates it. No install script is needed.

## 🔧 Steps

> [!NOTE]
> Every step starts with a read-only check and is safe to re-run. If the check shows the step is already done, skip the change.

### 1. Install uv

Shows whether uv is installed, and which version the repos offer. Expect `package uv is not installed` on a fresh system. **[🧪 tested]**

```console
$ rpm -q uv
$ dnf repoquery uv
```

Installs uv from Fedora's repos. It also installs `uvx`, a shortcut for running a tool once. Re-running only says "already installed". **[📖 docs-verified]**

```console
$ sudo dnf install uv
```

Prints the version. At the time of writing the repos carry 0.13.10; yours may be newer. **[📖 docs-verified]**

```console
$ uv --version
```

**Updates** come with the normal system update (chapter 02, or `sudo dnf upgrade uv`). Do not use `uv self update`: it refuses on a dnf install ("uv was installed through an external package manager and cannot update itself"), as uv's docs describe. **[📖 docs-verified]**

**Completions** need no setup: the Fedora package ships them for bash and fish (`/usr/share/bash-completion/completions/uv.bash` and `/usr/share/fish/vendor_completions.d/uv.fish`). Bash completion also needs the `bash-completion` package, which Fedora KDE already has. Open a new tab and type `uv ` then Tab to check. **[📖 docs-verified]**

```console
$ rpm -ql uv | grep -i completion
```

### 2. Python versions

**What Fedora's uv does differently.** The package ships `/etc/uv/uv.toml` with three settings: `python-preference = "system"` (uv uses Fedora's Python 3.15 unless told otherwise), `python-downloads = "manual"` (uv never downloads a Python by itself; `uv python install` is the explicit way) and `system-certs = true` (uv trusts Fedora's certificate store, so certificates you add with `update-ca-trust` work). So a project uses system Python 3.15 unless you **install** another version and then **pin** it. A project pinned to a version you have not installed fails with a "no interpreter found" style error until you install it. Read the file with `cat /etc/uv/uv.toml`; your own `~/.config/uv/uv.toml` overrides it. **[📖 docs-verified]**

Lists the Pythons uv finds (including downloadable ones; add `--only-installed` to hide those). **[📖 docs-verified]**

```console
$ uv python list
```

Downloads Python 3.13 (an explicit download, as Fedora's config requires) to `~/.local/share/uv/python` and puts a `python3.13` command in `~/.local/bin`. Re-running only says it is already installed. **[📖 docs-verified]**

```console
$ uv python install 3.13
```

Run this only after the install above. It writes a `.python-version` file in the current folder, so uv uses 3.13 for that project; use it for projects whose libraries do not support 3.15 yet. `uv python find` prints which interpreter uv would use here. **[📖 docs-verified]**

```console
$ uv python pin 3.13
$ uv python find
```

> [!NOTE]
> Do not add `--default` to `uv python install`. It would create `python` and `python3` commands in `~/.local/bin` that come before `/usr/bin` on your `PATH` and hide the system Python in your terminal. Managed Pythons are not updated by dnf: use `uv python upgrade` when you want newer patch releases.

<details>
<summary>Optional, not recommended: upstream uv behaviour</summary>

To get upstream uv's defaults back (prefer managed Pythons, download them automatically), put these lines in `~/.config/uv/uv.toml` (create the file if needed). Most people should keep Fedora's defaults and install and pin a version per project. **[📖 docs-verified]**

```toml
python-preference = "managed"
python-downloads = "automatic"
```

</details>

### 3. Projects

A project is a folder with a `pyproject.toml`. Creates one, adds a library, and runs a script. **[📖 docs-verified]**

```console
$ uv init myapp
$ cd myapp
$ uv add requests
$ uv run main.py
```

What you get:

| File | What it is |
| --- | --- |
| `pyproject.toml` | The project's name, Python version and list of libraries. You edit it (or let `uv add` do it). |
| `uv.lock` | The exact versions chosen. uv writes it; commit it to git. |
| `.venv/` | The project's private environment. uv creates and fills it; leave it out of git. |
| `.python-version` | The Python version for this project. |

`uv run` checks that `.venv` matches the lock file before running, so you rarely activate anything by hand. Two commands for when you need them explicitly: `uv lock` refreshes `uv.lock`, and `uv sync` makes `.venv` match it (for example after cloning a project). **[📖 docs-verified]**

```console
$ uv lock
$ uv sync
```

### 4. Quick scripts with inline dependencies

A single file can list its own libraries in a comment block, so it needs no project folder. Adds `requests` to the script's header, then runs it in a throwaway environment. **[📖 docs-verified]**

```console
$ uv add --script fetch.py requests
$ uv run fetch.py
```

(`uv init --script fetch.py` creates a new file with the header ready.) To run something once without installing it, `uvx ruff check .` works the same way. **[📖 docs-verified]**

### 5. A plain virtual environment

Use this when a tool just wants a `.venv` and a `requirements.txt`, not a uv project. Creates `.venv`, activates it, and installs from the file. **[📖 docs-verified]**

```console
$ uv venv
```

Activate it. The script differs per shell. In both shells `deactivate` leaves the environment. **[📖 docs-verified]**

bash:

```bash
source .venv/bin/activate
```

fish:

```fish
source .venv/bin/activate.fish
```

Then install from the file (works in both shells). **[📖 docs-verified]**

```console
$ uv pip install -r requirements.txt
```

> [!WARNING]
> Never run `sudo uv pip install --system`. It writes into the system Python, which is exactly what the core rule forbids.

### 6. Command-line tools (replaces pipx)

`uv tool` installs a Python program into its own hidden environment and puts its command in `~/.local/bin`, which is already on your `PATH` in both shells: bash through Fedora's default `~/.bashrc`, fish through `fish_add_path ~/.local/bin` in `~/.config/fish/conf.d/00-env.fish` (chapter 09). If you skipped chapter 09, create the fish file (works from either shell; chapter 09's `00-env.fish` already does this): `mkdir -p ~/.config/fish/conf.d`, then `echo 'fish_add_path -g ~/.local/bin' > ~/.config/fish/conf.d/05-local-bin.fish`. You do not need `uv tool update-shell`. Check first with the list. **[📖 docs-verified]**

```console
$ uv tool list
$ uv tool install ruff
$ uv tool upgrade --all
```

### 7. Packages that need compiling

Most libraries come as ready-made wheels and need nothing extra. A few ship only source code, and pip/uv then needs a compiler and the Python headers. Install them only when a build fails with `gcc: command not found` or `Python.h: No such file or directory`. **[📖 docs-verified]**

```console
$ rpm -q gcc python3-devel
$ sudo dnf install gcc python3-devel
```

`python3-devel` holds the headers of the system Python; uv's managed Pythons bring their own, but still need `gcc` and any `-devel` library the package asks for.

## ✅ Verify

Version, and the Pythons uv can see. **[📖 docs-verified]**

```console
$ uv --version
$ uv python list
```

A three-line smoke test: uv builds a temporary environment with `requests`, runs Python in it, and prints the version. Nothing is installed permanently. **[📖 docs-verified]**

```console
$ uv run --with requests python -c 'import requests; print(requests.__version__)'
```

The system Python is untouched. Expect `/usr/bin/python3`. **[📖 docs-verified]**

```console
$ command -v python3
```

## ⏪ Undo

Use only the parts you want to undo. **[📖 docs-verified]**

Empties uv's download cache (safe, it refills when needed).

```console
$ uv cache clean
```

Removes the tools you installed with uv, one by one, then everything uv stored: managed Pythons and tool environments. Delete project `.venv` folders by hand if you want them gone too.

```console
$ uv tool uninstall ruff
$ rm -rf ~/.local/share/uv
```

Removes uv itself.

```console
$ sudo dnf remove uv
```

## 📋 Cheat sheet

| Old habit | With uv |
| --- | --- |
| `pip install requests` (in a project) | `uv add requests` |
| `pip install -r requirements.txt` (plain venv) | `uv pip install -r requirements.txt` |
| `python -m venv .venv` | `uv venv` |
| `python main.py` | `uv run main.py` |
| `pipx install ruff` | `uv tool install ruff` |
| `pipx run ruff` | `uvx ruff` |
| `pyenv install 3.13` | `uv python install 3.13` |
| `pyenv local 3.13` | `uv python pin 3.13` |
| `pip freeze > requirements.txt` | `uv.lock` (automatic) |
| System library for a system tool | `sudo dnf install python3-<name>` |

## 📚 Sources

- uv installation (package-manager installs, self-update, completions): https://docs.astral.sh/uv/getting-started/installation/
- Python versions and `python-preference`: https://docs.astral.sh/uv/concepts/python-versions/ , https://docs.astral.sh/uv/reference/settings/#python-preference
- Projects (`init`, `add`, `run`, `lock`, `sync`): https://docs.astral.sh/uv/guides/projects/
- Scripts with inline metadata: https://docs.astral.sh/uv/guides/scripts/
- Virtual environments and `uv pip`: https://docs.astral.sh/uv/pip/environments/
- Tools (`uv tool`, `uvx`): https://docs.astral.sh/uv/guides/tools/ , https://docs.astral.sh/uv/concepts/tools/
- Configuration files and precedence: https://docs.astral.sh/uv/configuration/files/ ; `python-downloads`: https://docs.astral.sh/uv/reference/settings/#python-downloads ; `system-certs`: https://docs.astral.sh/uv/reference/settings/#system-certs
- Fedora package contents: `dnf repoquery -l uv`

🏠 [README](../README.md) · ⬅️ Previous: [🐚 09 Shells](09-shells.md) · Next: [🛠️ 11 C++ and VSCodium](11-cpp-vscodium.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
