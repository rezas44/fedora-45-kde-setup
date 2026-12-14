# 📦 03 Repositories

🏠 [README](../README.md) · ⬅️ Previous: [🔄 02 Updates and firmware](02-update-firmware.md) · Next: [🎬 04 Codecs and hardware video](04-codecs-hw-video.md) ➡️

## 🎯 What

Add the extra software sources this guide uses: RPM Fusion (free and nonfree), the Cisco OpenH264 repo, and the full Flathub remote for Flatpak apps.

## 💡 Why

- **RPM Fusion free** carries open-source software Fedora does not ship, mostly because of patent or legal concerns (for example the full `ffmpeg`). **RPM Fusion nonfree** carries redistributable software that is not open source (for example the NVIDIA driver and Steam, which RPM Fusion ships in separate nonfree sub-repos; they show up in `dnf repolist` below). Swapping to full `ffmpeg` happens in [04](04-codecs-hw-video.md). Both are community-run, not Fedora-run, so you are trusting a third party. Their packages are signed and you confirm the signing key on first install.
- **Cisco OpenH264** is Cisco's prebuilt H.264 codec. Cisco distributes the binary under its H.264 patent licence from MPEG LA, at no cost to you. That is why Fedora cannot ship the codec itself but can point to Cisco's repo. Fedora already defines the repo; it only has to be enabled.
- **Flathub** is the main source of Flatpak apps. If you enabled third-party repositories at first login, Fedora KDE already has a `flathub` remote (the check in step 4 tells you). Fedora also ships a second remote called `fedora` (Fedora's own Flatpaks, delivered as OCI images). Keep it: it is harmless and some Fedora-built apps come from it. When both offer the same app, install it from Flathub explicitly, for example `flatpak install flathub org.example.App`, or pick the Flathub source in Discover.
- Not added here: single-app repos such as Google Chrome or VSCodium. Add those only if you need them, and read what they ask you to trust. [Chapter 11](11-cpp-vscodium.md) does this for VSCodium.

Order of preference in this guide stays dnf, then COPR, then Flathub, then upstream.

## 🔧 Steps

> [!NOTE]
> Every step starts with a read-only check and is safe to re-run. If the check shows the repo is already set up, skip the change.

### 1. RPM Fusion free and nonfree

Shows whether the two release packages are installed. "is not installed" means you need the next command. **[🧪 tested]**

```console
$ rpm -q rpmfusion-free-release rpmfusion-nonfree-release
```

Installs both release packages for your Fedora version (`$(rpm -E %fedora)` expands to 45). It asks you to import the RPM Fusion signing key; check the prompt names RPM Fusion, then accept. **[📖 docs-verified]**

```console
$ sudo dnf install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
```

Re-running when installed only says "already installed". The release packages showing `@commandline` as their origin is normal. Secure Boot is not affected; these are package sources only.

### 2. AppStream metadata for Discover

Shows whether the catalogue packages are installed, so Discover can list RPM Fusion apps. **[🧪 tested]**

```console
$ rpm -q rpmfusion-free-appstream-data rpmfusion-nonfree-appstream-data
```

If either is missing, install them. The quotes stop the shell expanding the `*`. **[📖 docs-verified]**

```console
$ sudo dnf install 'rpmfusion-*-appstream-data'
```

rpmfusion.org also lists a `core` group update first. In dnf5 that is `sudo dnf update @core`; it is optional here. Do not use the dnf4 `groupupdate` form.

### 3. Cisco OpenH264

Shows whether the repo is enabled. It is often already on. **[🧪 tested]**

```console
$ dnf repo info fedora-cisco-openh264 | grep Status
```

If it says disabled, enable it (dnf5 syntax; the dnf4 `--set-enabled` flag is gone). **[📖 docs-verified]**

```console
$ sudo dnf config-manager setopt fedora-cisco-openh264.enabled=1
```

<details>
<summary>Where this setting is stored</summary>

The repo file lives in `/usr/share/dnf5/repos.d`, which updates may overwrite. `setopt` therefore stores your change as an override in `/etc/dnf/repos.override.d/`. `sudo dnf config-manager enable fedora-cisco-openh264` also works.

</details>

### 4. Flathub

Lists remotes with their filter column. `-` (empty) means unfiltered. **[🧪 tested]**

```console
$ flatpak remotes --columns=name,options,filter
```

Shows the system filter file. If only comment lines appear (the file says `# Unfiltered`), Flathub is full. **[🧪 tested]**

```console
$ grep -v '^#' /usr/share/flatpak/fedora-flathub.filter
```

No output from `grep` and `-` in the filter column mean you are done: Flathub is unfiltered. A filtered remote shows a file path in the filter column and the `grep` prints deny rules; a typical symptom is "Nothing matches X in remote flathub".

If `flathub` is missing from the list, add it. `--if-not-exists` makes this safe to re-run. **[📖 docs-verified]**

```console
$ flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
```

Only if the check showed a filter, remove it and refresh the catalogue. **[📖 docs-verified]**

```console
$ sudo flatpak remote-modify --no-filter --enable flathub
$ flatpak update --appstream
```

Do not add a second user-scope `flathub` remote next to the system one.

## ✅ Verify

Lists enabled repos. Expect `fedora`, `updates`, `fedora-cisco-openh264`, `rpmfusion-free`, `rpmfusion-free-updates`, `rpmfusion-nonfree` and `rpmfusion-nonfree-updates`. Extra RPM Fusion sub-repos (`rpmfusion-nonfree-nvidia-driver`, `rpmfusion-nonfree-steam`) may appear; they are harmless on this Intel-graphics laptop. **[🧪 tested]**

```console
$ dnf repolist
```

Lists Flatpak remotes in detail. Expect `fedora` (oci) and `flathub`, with no filter. **[🧪 tested]**

```console
$ flatpak remotes -d
```

## ⏪ Undo

- **RPM Fusion:** removes the repo definitions. Packages already installed from RPM Fusion stay but will no longer receive updates. **[📖 docs-verified]**

  ```console
  $ sudo dnf remove rpmfusion-free-release rpmfusion-nonfree-release
  ```

- **AppStream data:** **[📖 docs-verified]**

  ```console
  $ sudo dnf remove 'rpmfusion-*-appstream-data'
  ```

- **Cisco OpenH264:** **[📖 docs-verified]**

  ```console
  $ sudo dnf config-manager setopt fedora-cisco-openh264.enabled=0
  ```

- **Flathub:** removes the remote; installed Flatpaks from it need `--force` or removal first. **[📖 docs-verified]**

  ```console
  $ sudo flatpak remote-delete flathub
  ```

## 📚 Sources

- RPM Fusion configuration (release RPMs, free/nonfree definitions, openh264, AppStream): https://rpmfusion.org/Configuration
- dnf5 command reference (`repolist`): https://dnf5.readthedocs.io/en/latest/dnf5.8.html
- dnf5 `config-manager` (`setopt`, `enable`): https://dnf5.readthedocs.io/en/latest/dnf5_plugins/config-manager.8.html
- Cisco OpenH264 binary licence: https://www.openh264.org/BINARY_LICENSE.txt
- Flathub setup for Fedora: https://flathub.org/setup/Fedora
- Flatpak command reference: https://docs.flatpak.org/en/latest/flatpak-command-reference.html
- Fedora change, Unfiltered Flathub: https://fedoraproject.org/wiki/Changes/Unfiltered_Flathub
- Fedora Discussion, filtered Flathub remote: https://discussion.fedoraproject.org/t/flathub-remote-is-set-with-a-filtered-option/191575

🏠 [README](../README.md) · ⬅️ Previous: [🔄 02 Updates and firmware](02-update-firmware.md) · Next: [🎬 04 Codecs and hardware video](04-codecs-hw-video.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
