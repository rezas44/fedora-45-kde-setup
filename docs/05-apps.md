# 🧩 05 Apps

🏠 [README](../README.md) · ⬅️ Previous: [🎬 04 Codecs and hardware video](04-codecs-hw-video.md) · Next: [💻 06 ThinkPad hardware](06-thinkpad.md) ➡️

Requires [03 Repositories](03-repositories.md) (RPM Fusion) and [04 Codecs and hardware video](04-codecs-hw-video.md).

## 🎯 What

Install VLC, remove LibreOffice, and check that KDE Connect is present and running.

## 💡 Why

- VLC plays nearly any file. Fedora's own repo carries it, so no third-party source is needed for the player itself. RPM Fusion's `vlc-plugins-freeworld` adds the patent-encumbered codecs (H.264, AAC and similar) that Fedora's build leaves out.
- LibreOffice is installed by default on Fedora KDE. If you do not use it, removing it frees disk space. Nothing outside LibreOffice depends on it, so no KDE component goes with it.
- KDE Connect is installed by default on this machine. It links your phone and laptop (notifications, file sharing, clipboard). Only a check is needed here.

## 🔧 Steps

> [!NOTE]
> Every step starts with a read-only check and is safe to re-run. If the check shows the step is already done, skip the change.

### 1. VLC

Shows which repo supplies VLC and its codec add-on. VLC 3.0.24 comes from Fedora itself (`fedora`); the add-on comes from RPM Fusion free. **[🧪 tested]**

```console
$ dnf repoquery --qf '%{name} %{repoid}\n' vlc vlc-plugins-freeworld
```

Shows whether they are already installed. "is not installed" means you need the next command. **[🧪 tested]**

```console
$ rpm -q vlc vlc-plugins-freeworld
```

Installs VLC and the codec add-on. Re-running only says "already installed". **[📖 docs-verified]**

```console
$ sudo dnf install vlc vlc-plugins-freeworld
```

The add-on contains VLC plugins only, not kernel modules, so Secure Boot is not involved.

### 2. Remove LibreOffice

Lists every installed LibreOffice package, so you know what will go. **[🧪 tested]**

```console
$ rpm -qa 'libreoffice*' | sort
```

Fedora groups these packages in a hidden group. Shows its ID (`libreoffice`) and whether it is installed. **[🧪 tested]**

```console
$ dnf group list --hidden | grep -i libreoffice
$ dnf group info libreoffice
```

Confirms that no package outside LibreOffice requires it. Expect no output. **[🧪 tested]**

```console
$ dnf repoquery --installed --whatrequires 'libreoffice*' --qf '%{name}\n' | grep -v '^libreoffice'
```

> [!WARNING]
> Read the transaction summary before confirming each removal. dnf lists exactly what it will remove; answer N if anything other than `libreoffice-*` packages (and their own fonts or libraries) appears.

First remove the group. dnf5 keeps its record of installed groups in its system state directory, `/usr/lib/sysimage/libdnf5/`, and `group remove` marks the group as removed there (`man dnf5-group`). That is the whole "reset": there is nothing else to clear. Do not edit those files by hand. **[📖 docs-verified]**

```console
$ sudo dnf group remove libreoffice
```

Packages you installed yourself, or that another group needs, can stay behind. Remove whatever LibreOffice packages are left. Quote the `*` so the shell does not expand it. **[📖 docs-verified]**

```console
$ sudo dnf remove 'libreoffice*'
```

Want LibreOffice back later without the RPMs? Install the Flatpak instead: `flatpak install flathub org.libreoffice.LibreOffice`.

### 3. KDE Connect

Shows the packages and whether the background service is running. **[🧪 tested]**

```console
$ rpm -q kdeconnectd kde-connect
$ pgrep -a kdeconnectd
```

Nothing to install if both packages are listed and `pgrep` prints a process. Opening the firewall for pairing is done in chapter 07.

<details>
<summary>If KDE Connect is missing</summary>

Install it with `sudo dnf install kde-connect`.

</details>

## ✅ Verify

VLC prints its version (3.0.x) and both packages are listed. **[📖 docs-verified]**

```console
$ vlc --version | head -1
$ rpm -q vlc vlc-plugins-freeworld
```

LibreOffice: the group now reads "Installed: no" and no packages are listed. **[📖 docs-verified]**

```console
$ dnf group info libreoffice | grep -i installed
$ rpm -qa 'libreoffice*'
```

## ⏪ Undo

Reinstall LibreOffice with its group, or remove VLC. **[📖 docs-verified]**

```console
$ sudo dnf group install libreoffice
$ sudo dnf remove vlc vlc-plugins-freeworld
```

## 📚 Sources

- VLC in Fedora: https://packages.fedoraproject.org/pkgs/vlc/vlc/
- RPM Fusion (`vlc-plugins-freeworld`, free repo): https://rpmfusion.org
- dnf5 group command (`group list --hidden`, `group info`, `group remove`): https://dnf5.readthedocs.io/en/latest/commands/group.8.html
- dnf5 remove command: https://dnf5.readthedocs.io/en/latest/commands/remove.8.html
- dnf5 command reference: https://dnf5.readthedocs.io/en/latest/dnf5.8.html

🏠 [README](../README.md) · ⬅️ Previous: [🎬 04 Codecs and hardware video](04-codecs-hw-video.md) · Next: [💻 06 ThinkPad hardware](06-thinkpad.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
