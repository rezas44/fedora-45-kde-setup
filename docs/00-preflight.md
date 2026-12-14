# 🛫 00 Preflight

🏠 [README](../README.md) · Next: [⚡ 01 dnf configuration](01-dnf-config.md) ➡️

## 🎯 What

A read-only checkpoint. You confirm the release, hardware, disk layers and Secure Boot state before changing anything. Every command here only reads information, so every step is safe to re-run and doubles as its own check.

## 💡 Why

Later chapters assume Fedora 45 KDE on Btrfs, Fedora's default. **Disk encryption and Secure Boot are optional:** every chapter works with or without them, and says so where it makes a difference.

| Optional feature | With it | Without it | Can you change it later? |
| --- | --- | --- | --- |
| 🔐 **Disk encryption (LUKS2)** | Someone who steals the laptop can't read your files. You type a passphrase at every start | Faster start, but anyone who has the laptop can read the disk | Not easily. Choose it in the Fedora installer. Adding it later usually means backing up and reinstalling |
| 🛡️ **Secure Boot** | The laptop only starts signed boot software and kernels. Fedora supports it with no extra work | Unsigned kernel modules load without extra steps | Yes, in the BIOS at any time |

For a laptop that leaves the house, encryption is worth it. The author uses both.

If you want Secure Boot, check it here even if the BIOS says "Enabled". An easy-to-miss firmware state, Setup Mode, silently turns it off.

## 🔧 Steps

> [!NOTE]
> Output below is from the author's machine, which uses encryption and Secure Boot. Your device names differ. The `luks-<uuid>` name is unique per install, so do not copy ours.

### 1. Release

Prints the exact Fedora release and edition. **[🧪 tested]**

```console
$ cat /etc/os-release
```

Expect `VERSION_ID=45` and a name containing `KDE Plasma Desktop Edition`.

### 2. Machine

Shows OS, kernel, laptop model and BIOS version on one screen. **[🧪 tested]**

```console
$ hostnamectl
```

Expect `Hardware Model: ThinkPad X1 Carbon Gen 8` and `Operating System: Fedora Linux 45 (KDE Plasma Desktop Edition)`. Note the `Firmware Version`; firmware updates are handled in a later chapter.

### 3. CPU and RAM

Shows the CPU model and thread count. **[🧪 tested]**

```console
$ lscpu | grep -E 'Model name|^CPU\(s\)'
```

Expect `Intel(R) Core(TM) i5-10310U` and `CPU(s): 8`.

Shows installed and free memory. **[🧪 tested]**

```console
$ free -h
```

Expect a `Mem:` total of about `15Gi` on a 16 GB machine (some memory is reserved for graphics).

### 4. Disk layers

Lists disks with filesystem types so you can see Btrfs, and encryption if you chose it. **[🧪 tested]**

```console
$ lsblk -f
```

**With encryption** (trimmed):

```text
sda
├─sda1  vfat        FAT32  /boot/efi
├─sda2  ext4        1.0    /boot
└─sda3  crypto_LUKS 2
  └─luks-...  btrfs  fedora  /home  /
zram0   swap
```

`crypto_LUKS` with version `2` is the LUKS2 container, and `btrfs` sits on top of it.

**Without encryption,** the `crypto_LUKS` line is missing and `btrfs` sits directly on the partition:

```text
sda
├─sda1  vfat   FAT32  /boot/efi
├─sda2  ext4   1.0    /boot
└─sda3  btrfs  fedora  /home  /
zram0   swap
```

Both are fine. An unencrypted ext4 `/boot` and a vfat `/boot/efi` are normal for Fedora, not errors.

Shows the root filesystem type and mount options. **[🧪 tested]**

```console
$ findmnt -no FSTYPE,OPTIONS /
```

Expect it to start with `btrfs` and include `compress=zstd:1` and `subvol=/root`.

<details>
<summary>Advanced: confirm LUKS2 and subvolumes as root (optional)</summary>

Both commands only read. Use your own device from `lsblk` (here `sda3`; NVMe machines use something like `nvme0n1p3`).

Only with encryption: prints the LUKS header; look for `Version: 2`. **[📖 docs-verified]**

```console
$ sudo cryptsetup luksDump /dev/sda3 | head -20
```

Lists the Btrfs subvolumes; expect `root` and `home` on a default install. **[📖 docs-verified]**

```console
$ sudo btrfs subvolume list /
```

Do not run `btrfs check`, `btrfs balance` or anything that writes to the LUKS header here.

</details>

### 5. Secure Boot (optional)

Says whether Secure Boot is enforcing signature checks right now. **[🧪 tested]**

```console
$ mokutil --sb-state
```

With Secure Boot on:

```text
SecureBoot enabled
```

With Secure Boot off:

```text
SecureBoot disabled
```

If you turned it off on purpose, that's fine: skip to step 6. The rest of this step is for readers who want it on.

Setup Mode output (the trap), as reported for mokutil 0.7.x on a ThinkPad:

```text
SecureBoot disabled
Platform is in Setup Mode
```

> [!WARNING]
> In Setup Mode the BIOS can still show "Secure Boot: Enabled" while Linux is not enforcing anything. Trust `mokutil`. Wording varies by mokutil version, so match on "enabled" and the absence of "Setup Mode".

**Fix, only if you want Secure Boot and see Setup Mode:**

1. Reboot into the BIOS setup (on most ThinkPads: press `Enter`, then `F1` at the Lenovo logo).
2. Open the Security > Secure Boot page.
3. Choose the option that restores the factory (default) keys. Do **not** choose "Reset to Setup Mode" or "Clear All Secure Boot Keys"; those cause this state.
4. Make sure Secure Boot is **On**, save and exit.
5. Boot Fedora and re-run `mokutil --sb-state`.

> [!NOTE]
> Menu names vary by BIOS version. Look for wording like "Restore Factory Keys". These steps are not verified against a Gen 8 BIOS; they follow the Lenovo and Fedora pages below. **[📖 docs-verified]**

> [!NOTE]
> Restoring factory keys may drop keys you enrolled yourself. MOK entries live separately and usually survive, but you may need to re-enroll them. This only matters if you have signed your own kernel modules.

<details>
<summary>Advanced: read the Setup Mode flag directly</summary>

Reads the firmware's Setup Mode variable without root. The first four numbers are attributes; the last is the value, `0` for normal User Mode and `1` for Setup Mode. **[🧪 tested]**

```console
$ od -An -t u1 /sys/firmware/efi/efivars/SetupMode-8be4df61-93ca-11d2-aa0d-00e098032b8c
```

Healthy output: `6 0 0 0 0`. The same command on `SecureBoot-8be4df61-93ca-11d2-aa0d-00e098032b8c` ends in `1` when Secure Boot is on, and `0` when it's off.

</details>

### 6. Your account and shells

Every chapter uses `sudo`, which works only if your user is in the `wheel` group. The installer adds the user you created when "Make this user administrator" was ticked. Shows your groups. Expect `wheel` in the list. Other chapters say so when they need another group (chapter 12 adds `libvirt`). **[🧪 tested]**

```console
$ id -nG
```

<details>
<summary>`wheel` is missing</summary>

You need the root password for this, because `sudo` won't work yet. Replace `yourname` with your user, then log out and back in. **[📖 docs-verified]**

```console
$ su -c 'usermod -aG wheel yourname'
```

If root has no password (Fedora's default when an admin user exists), boot the installer USB or ask whoever set up the machine.

</details>

Shows which shells are installed. This guide works in **bash** (Fedora's default) and **fish** (from chapter 09), and every command is written to run in both. **[🧪 tested]**

```console
$ cat /etc/shells
```

## ✅ Verify

Everything above is the verification. You are ready for chapter 01 when:

- `VERSION_ID=45` and the KDE Plasma edition name appear.
- `lsblk -f` shows `btrfs`. If you chose encryption, it sits on top of `crypto_LUKS` (version 2).
- `findmnt /` shows `btrfs` with `subvol=/root`.
- `mokutil --sb-state` matches your choice. If you want Secure Boot, it prints `SecureBoot enabled` and no "Setup Mode" line.
- `id -nG` lists `wheel`.

## ⏪ Undo

Nothing to undo; no command here changes the system. If you changed BIOS keys, you can revisit the same BIOS page and change them back.

## 📚 Sources

- mokutil: https://github.com/lcp/mokutil (see `man mokutil`)
- Fedora UEFI Secure Boot: https://docs.fedoraproject.org/en-US/quick-docs/uefi-secure-boot/
- hostnamectl: https://www.freedesktop.org/software/systemd/man/latest/hostnamectl.html
- os-release: https://www.freedesktop.org/software/systemd/man/latest/os-release.html
- `man lsblk`, `man lscpu`, `man free`, `man findmnt`
- cryptsetup luksDump: https://man7.org/linux/man-pages/man8/cryptsetup.8.html
- Btrfs subvolume: https://btrfs.readthedocs.io/en/latest/btrfs-subvolume.html
- Lenovo Secure Boot (pointer only, not fetched during research): https://support.lenovo.com/us/en/solutions/ht500568
- Setup Mode report with mokutil output: https://github.com/archledger/irlume/pull/1076
- EFI variable layout (attributes + value): https://docs.nvidia.com/jetson/archives/r39.2.1/DeveloperGuide/SD/Security/SecureBoot/QuickStartThor.html

🏠 [README](../README.md) · Next: [⚡ 01 dnf configuration](01-dnf-config.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
