<div align="center">

<img src="docs/assets/banner.svg" alt="Fedora 45 KDE Setup: Beyond Post-Install" width="100%">

# Fedora 45 KDE Setup: Beyond Post-Install

**From a fresh install to a complete daily driver: updates, codecs, ThinkPad tuning, firewall, SELinux, shells, Python, C++, containers and virtual machines.**

[![Fedora 45](https://img.shields.io/badge/Fedora-45-51A2DA?style=for-the-badge&logo=fedora&logoColor=white)](https://fedoraproject.org/kde/)
[![KDE Plasma 6.8](https://img.shields.io/badge/KDE_Plasma-6.8-1D99F3?style=for-the-badge&logo=kde&logoColor=white)](https://kde.org/plasma-desktop/)
[![ThinkPad X1 Carbon Gen 8](https://img.shields.io/badge/ThinkPad-X1_Carbon_Gen_8-E2231A?style=for-the-badge&logo=lenovo&logoColor=white)](#-hardware)

[![Disk encryption: optional](https://img.shields.io/badge/disk_encryption-optional-6f42c1?style=flat-square)](docs/00-preflight.md)
[![Secure Boot: optional](https://img.shields.io/badge/Secure_Boot-optional-2ea44f?style=flat-square)](docs/00-preflight.md)
[![Shells](https://img.shields.io/badge/shells-bash_%2B_fish-4EAA25?style=flat-square&logo=gnubash&logoColor=white)](docs/09-shells.md)
[![Code: MIT](https://img.shields.io/badge/code-MIT-yellow?style=flat-square)](LICENSE)
[![Docs: CC BY-SA 4.0](https://img.shields.io/badge/docs-CC_BY--SA_4.0-lightgrey?style=flat-square)](docs/LICENSE)
[![Written with Claude Code](https://img.shields.io/badge/written_with-Claude_Code-D97757?style=flat-square&logo=claude&logoColor=white)](#-how-this-guide-was-made)

**[🚀 Start here](docs/00-preflight.md)** · **[🧭 All chapters](#-navigation-map)** · **[🐚 Dotfiles](dotfiles/)** · **[🐞 Report a problem](https://github.com/rezas44/fedora-45-kde-setup/issues)**

</div>

---

A guide that goes beyond the usual post-install checklist: it takes a fresh Fedora 45 KDE Plasma install on a ThinkPad X1 Carbon Gen 8 to a complete daily driver, from first updates to shells, containers and virtual machines.

Written and tested by [rezas44](https://github.com/rezas44) with [Claude Code](https://claude.com/claude-code) (see [How this guide was made](#-how-this-guide-was-made)).

## 📑 Table of contents

- [✨ About](#-about)
- [💻 Hardware](#-hardware)
- [👥 Who this is for](#-who-this-is-for)
- [🚀 How to use](#-how-to-use)
- [📏 Conventions](#-conventions)
- [🧭 Navigation map](#-navigation-map)
- [🔗 Related projects](#-related-projects)
- [⏳ Deferred](#-deferred)
- [🤖 How this guide was made](#-how-this-guide-was-made)
- [📜 License](#-license)

## ✨ About

This repository is a set of Markdown chapters, read in order, that configure Fedora 45 KDE Plasma Edition after installation: package manager tuning, updates and firmware, repositories, codecs and hardware video, apps, ThinkPad specifics, firewall, SELinux, shells, Python, C++ and a code editor, containers and virtualization, plus an optional desktop theme.

Goals:

- 🪜 **Simple first.** General and simple setup first, advanced topics later.
- 📦 **dnf first.** `dnf` for software wherever possible. When something cannot come from `dnf`, the order is COPR, then Flathub, then upstream, and the chapter says why in one line.
- 🔁 **Safe to re-run.** Every step starts with a "check first" line because your system may not be fresh.
- 🧱 **One layout.** Every chapter uses the same sections: 🎯 What, 💡 Why, 🔧 Steps, ✅ Verify, ⏪ Undo, 📚 Sources.
- ✋ **No magic scripts.** There are no install scripts for the guide itself. You copy and paste commands and copy the files in `dotfiles/`.
- 🐚 **Bash stays your login shell.**

## 💻 Hardware

The guide is written and tested on this machine. Other hardware will work for most chapters, but the ThinkPad and Intel graphics steps are specific to it.

| | Item | Detail |
| :---: | --- | --- |
| 💻 | Laptop | ThinkPad X1 Carbon Gen 8 |
| 🧠 | CPU | Intel Core i5-10310U, 10th generation (Comet Lake) |
| 🎨 | Graphics | Intel UHD Graphics |
| 🧮 | RAM | 16 GB |
| 💾 | Storage | 512 GB SSD |
| 🔐 | Disk layout | Fedora default Btrfs, with LUKS2 encryption (optional) |
| 🛡️ | Secure Boot | On (optional) |
| 🐧 | OS | Fedora 45 KDE Plasma Edition |

> [!NOTE]
> **Last verified:** 2026-12-11 on Fedora 45, kernel 7.3.8, KDE Plasma 6.8.4.

> [!TIP]
> **Disk encryption and Secure Boot are your choice.** The guide works with both, either or neither. [Chapter 00](docs/00-preflight.md) compares them. Decide on encryption before you install Fedora, because it's hard to add later.

## 👥 Who this is for

Readers from complete beginners to advanced users. Each command gets a one-sentence plain-language explanation. Advanced detail is placed inside collapsible `<details>` blocks, so beginners can skip it.

## 🚀 How to use

1. 📥 **Get the files:** download the repository as a ZIP from GitHub, or run `git clone https://github.com/rezas44/fedora-45-kde-setup.git`, into `~/Projects/fedora-45-kde-setup`. Chapter 09 copies files from its `dotfiles/` folder.
2. 📖 **Go in order:** start with a fresh (or existing) Fedora 45 KDE install and work through the chapters in order, `00` to `13`. Chapter `15` (the Oxygen theme) is optional, at any time after `02`.
3. 🔍 **Check first:** in each step, run the "check first" line. If it shows the step is already done, skip it.
4. ▶️ **Run, then verify:** run the command, then run the verify command.
5. ⏪ **Undo if needed:** if something goes wrong, use the Undo section where one exists.

> [!TIP]
> Read a chapter fully before running anything from it. Commands that change your system are marked, and you stay in control of when they run.

## 📏 Conventions

**Command tags:**

| Tag | Meaning |
| --- | --- |
| **[🧪 tested]** | A read-only command that was run on the author's machine. |
| **[📖 docs-verified]** | Not run by the author's tooling (it changes the system, needs `sudo`, or depends on an earlier step); checked against the cited documentation. You may confirm it by running it yourself. |

**Prompts:**

- `$` means run as your normal user.
- Commands that need administrator rights show `sudo` explicitly. The `#` root prompt is never used in this guide.

```console
$ whoami
$ sudo dnf upgrade --refresh
```

**Shells:**

- Every command after a `$` works in both **bash** (Fedora's default) and **fish** (set up in chapter 09). Paste it into either.
- When the two shells need different commands, both are shown, labelled.
- Settings that must survive a new terminal are given for both shells, as one small file each: `~/.bashrc.d/<NN>-<name>.sh` for bash and `~/.config/fish/conf.d/<NN>-<name>.fish` for fish. The guide never edits `~/.bashrc` itself and doesn't use fish's hidden universal variables (`set -U`).
- `bash tools/check-commands.sh` parses every command in the guide with both shells (nothing is run) and flags settings given for only one shell. Run it after editing a chapter.

**Groups:**

- `sudo` needs your user in the `wheel` group (chapter 00 checks it). A chapter that needs another group says which one, why, and how to check it (`id -nG`). Groups are only added when needed.

**Alerts** use GitHub syntax:

> [!NOTE]
> Extra information worth knowing.

> [!TIP]
> A shortcut or better way to do it.

> [!WARNING]
> Something that can cause problems if ignored.

> [!CAUTION]
> Something that can cause data loss or break your system.

## 🧭 Navigation map

Levels: 🟢 beginner · 🟡 intermediate · 🔴 advanced

| | Chapter | Topic | Level |
| :---: | --- | --- | :---: |
| 🛫 | [00 Preflight](docs/00-preflight.md) | System info, optional disk encryption and Secure Boot | 🟢 |
| ⚡ | [01 dnf configuration](docs/01-dnf-config.md) | dnf5 tuning before the first update | 🟢 |
| 🔄 | [02 Updates and firmware](docs/02-update-firmware.md) | Full upgrade, `fwupd`, reboot | 🟢 |
| 📦 | [03 Repositories](docs/03-repositories.md) | RPM Fusion free/nonfree, Flathub, openh264 | 🟢 |
| 🎬 | [04 Codecs and hardware video](docs/04-codecs-hw-video.md) | ffmpeg swap, multimedia groups, `intel-media-driver`, `vainfo` | 🟡 |
| 🧩 | [05 Apps](docs/05-apps.md) | VLC, removing LibreOffice apps, KDE Connect check | 🟢 |
| 💻 | [06 ThinkPad hardware](docs/06-thinkpad.md) | Fingerprint, charge limits, TrackPoint, optional `thinkfan` | 🟡 |
| 🔥 | [07 Firewall](docs/07-firewalld.md) | Tighter zone, KDE Connect only | 🟡 |
| 🔒 | [08 SELinux](docs/08-selinux.md) | Survival guide | 🟡 |
| 🐚 | [09 Shells](docs/09-shells.md) | fish (daily), bash (fallback), Starship, shared tools | 🟡 |
| 🐍 | [10 Python with uv](docs/10-python-uv.md) | `uv` workflow, system Python left alone | 🟡 |
| 🛠️ | [11 C++ and VSCodium](docs/11-cpp-vscodium.md) | GCC, CMake, clangd, and an editor that builds and debugs | 🟡 |
| 🦭 | [12 Containers](docs/12-containers.md) | podman, podman-compose, Podman Desktop, Quadlet | 🔴 |
| 💿 | [13 KVM](docs/13-kvm.md) | `@virtualization`, virt-manager | 🔴 |
| 🔐 | [14 Hardening](docs/14-hardening.md) | Deferred placeholder | ⏳ |
| 🎨 | [15 Oxygen theme](docs/15-oxygen-theme.md) | Optional: the Oxygen look for the whole desktop | 🟢 |

Shell configuration files used by [chapter 09](docs/09-shells.md) live in [`dotfiles/`](dotfiles/).

## 🔗 Related projects

Both are separate, planned projects.

- 📦 **Distrobox personal container**: a personal development container with install scripts and a GUI later.
- 🎧 **Dolby Atmos on Linux**: it will ship instructions and scripts only, and never any Windows driver files.

## ⏳ Deferred

These topics are out of scope for now and have placeholder pages:

- 📸 [Btrfs snapshots and rollback](docs/deferred/btrfs-snapshots.md)
- 🔐 [Hardening](docs/14-hardening.md)

🚫 **Deliberately not used:** TLP and auto-cpufreq (Fedora's tuned-ppd is enough, see [06](docs/06-thinkpad.md)), and zsh, Oh My Zsh, Oh My Fish, Powerlevel10k and ble.sh ([09](docs/09-shells.md) uses fish + Starship).

## 🤖 How this guide was made

This guide was researched, written and reviewed with [Claude Code](https://claude.com/claude-code), Anthropic's AI coding assistant, working with the author:

- 🤖 **Claude Code** researched each topic against Fedora's documentation, upstream projects and the man pages on the author's machine; wrote the chapters, the `dotfiles/` and `tools/check-commands.sh`; and reviewed every chapter with separate reviewer agents before it was accepted.
- 🧑‍💻 **The author** set the scope and every design decision, reviewed and approved each chapter, and ran every system-changing command on the hardware listed above. Commands marked **[🧪 tested]** were run on that machine; **[📖 docs-verified]** ones were checked against the cited sources.

> [!IMPORTANT]
> AI-assisted writing can still be wrong. If a step fails or a source has changed, please [open an issue](https://github.com/rezas44/fedora-45-kde-setup/issues).

## 📜 License

This repository uses two licenses:

- 📝 **Documentation** (`README.md` and everything in `docs/`) is licensed under [CC BY-SA 4.0](docs/LICENSE). You may share and adapt it with attribution, under the same license.
- ⚙️ **Code** (`dotfiles/` and any other code) is licensed under the [MIT License](LICENSE).

Copyright (c) 2026 rezas44

---

<div align="center">

⭐ **If this guide helped you, consider giving it a star.** ⭐

[⬆ Back to top](#fedora-45-kde-setup-beyond-post-install)

</div>
