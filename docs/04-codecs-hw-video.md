# 🎬 04 Codecs and hardware video

🏠 [README](../README.md) · ⬅️ Previous: [📦 03 Repositories](03-repositories.md) · Next: [🧩 05 Apps](05-apps.md) ➡️

Requires [03 Repositories](03-repositories.md): the RPM Fusion free and nonfree repos must be enabled first.

## 🎯 What

Install the full `ffmpeg` and the multimedia codec set, and switch the Intel video driver to the RPM Fusion build so the GPU can decode and encode video.

## 💡 Why

- Fedora ships a trimmed `ffmpeg-free` because of patent and legal concerns. RPM Fusion's full `ffmpeg` plays and converts far more formats.
- The `multimedia` group pulls in the GStreamer plugins that KDE apps and browsers use for audio and video.
- Your Intel UHD graphics (Comet Lake) use the `iHD` VA-API driver for hardware video decoding, which saves battery and CPU. RPM Fusion recommends its `intel-media-driver` for recent Intel hardware, and it replaces Fedora's `libva-intel-media-driver` build. This guide does not claim an exact list of what differs.
- Not needed here: `mesa-freeworld` is mainly for AMD graphics, so skip it on Intel.
- All packages here are userspace only: no kernel modules, so Secure Boot is not affected.

## 🔧 Steps

> [!NOTE]
> Every step starts with a read-only check and is safe to re-run. If the check shows the step is already done, skip the change.

### 1. Swap ffmpeg-free for ffmpeg

Shows which of the two is installed. You want `ffmpeg` present and `ffmpeg-free` "is not installed". **[🧪 tested]**

```console
$ rpm -q ffmpeg ffmpeg-free
```

If `ffmpeg-free` is installed, replace it. `--allowerasing` lets dnf remove the limited `*-free` libraries the full `ffmpeg` replaces. **[📖 docs-verified]**

```console
$ sudo dnf swap ffmpeg-free ffmpeg --allowerasing
```

If neither is installed, a plain install is enough. **[📖 docs-verified]**

```console
$ sudo dnf install ffmpeg
```

### 2. Multimedia group

Shows whether the group is installed ("Installed: yes"). **[🧪 tested]**

```console
$ dnf group info multimedia | head -n 12
```

Installs the group without optional extras. This is the dnf5 form given on rpmfusion.org; the old `groupupdate` form is dnf4 and is not used here. Re-running is safe. **[📖 docs-verified]**

```console
$ sudo dnf install @multimedia --setopt="install_weak_deps=False" --exclude=PackageKit-gstreamer-plugin
```

<details>
<summary>About the excluded package</summary>

`--exclude=PackageKit-gstreamer-plugin` only stops a new install of that package. If it is already on your system it stays, which is harmless on KDE.

</details>

### 3. Intel VA-API driver

Shows which driver build is installed. **[🧪 tested]**

```console
$ rpm -q libva-intel-media-driver intel-media-driver
```

If `libva-intel-media-driver` (Fedora's build) is installed, swap it for RPM Fusion's. A fresh install usually has it because the `multimedia` group lists it. **[📖 docs-verified]**

```console
$ sudo dnf swap libva-intel-media-driver intel-media-driver --allowerasing
```

If neither is installed, a plain install is enough. If `intel-media-driver` is already installed, nothing to do. **[📖 docs-verified]**

```console
$ sudo dnf install intel-media-driver
```

The swap errors with "no match for remove spec" when Fedora's build is absent; that is why you check first.

### 4. libva-utils

Shows whether `vainfo` is available. **[🧪 tested]**

```console
$ rpm -q libva-utils
```

Installs the `vainfo` tool, which asks the GPU driver what it can do. **[📖 docs-verified]**

```console
$ sudo dnf install libva-utils
```

<details>
<summary>Browser hardware decoding (unverified)</summary>

Whether Firefox uses VA-API on Fedora 45 is not verified in this guide. To see for yourself, open `about:support` in Firefox and check the Media section for hardware decoding. Treat the result as your own finding, not a guarantee.

</details>

## ✅ Verify

Shows the first line of the ffmpeg version output. Expect an `ffmpeg version` line from RPM Fusion's build. **[🧪 tested]**

```console
$ ffmpeg -version | head -1
```

Expect a line naming the Intel iHD driver (the driver file is `iHD_drv_video.so`), followed by supported profiles such as H264 and HEVC. **[🧪 tested]**

```console
$ vainfo | grep -i iHD
```

## ⏪ Undo

Reverse the swaps. The multimedia group is left installed; remove individual packages only if you know you do not need them. `ffmpeg-free` comes from Fedora's own repo, and `--allowerasing` is needed because RPM Fusion's libav libraries conflict with it. After going back to `ffmpeg-free`, the group's optional `libavcodec-freeworld` may be wanted; RPM Fusion says it complements `ffmpeg-free`. **[📖 docs-verified]**

These reverse the swaps above using the same `dnf swap` command documented in `man dnf5-swap`; they are not tested on the author's machine.

> [!WARNING]
> Read the transaction summary before confirming. dnf lists exactly what it will remove; stop if anything surprises you.

```console
$ sudo dnf swap ffmpeg ffmpeg-free --allowerasing
$ sudo dnf swap intel-media-driver libva-intel-media-driver --allowerasing
```

`libva-utils` can stay; it is a small diagnostic tool (`sudo dnf remove libva-utils` to remove it).

## 📚 Sources

- RPM Fusion multimedia howto (ffmpeg swap, `multimedia` group, `intel-media-driver`): https://rpmfusion.org/Howto/Multimedia
- dnf5 swap command (`swap`, `--allowerasing`): https://dnf5.readthedocs.io/en/latest/commands/swap.8.html
- dnf5 command reference (`install`, groups): https://dnf5.readthedocs.io/en/latest/dnf5.8.html
- libva-utils (`vainfo`): https://github.com/intel/libva-utils

🏠 [README](../README.md) · ⬅️ Previous: [📦 03 Repositories](03-repositories.md) · Next: [🧩 05 Apps](05-apps.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
