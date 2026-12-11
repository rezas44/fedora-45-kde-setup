# 💿 12 KVM

🏠 [README](../README.md) · ⬅️ Previous: [🦭 11 Containers](11-containers.md) · Next: [🔐 13 Hardening](13-hardening.md) ➡️

Requires a finished [07 Firewall](07-firewalld.md) (the default zone is `public`). Install steps and the image-folder checks in step 6 use `sudo`; everything else runs as your normal user.

## 🎯 What

Set up **KVM** (the Linux kernel's built-in virtual machine support) with **libvirt** (the VM manager) and **virt-manager** (the graphical app), so you can run full virtual machines such as Windows or other Linux distributions.

## 💡 Why

- KVM uses the CPU's hardware virtualization (VT-x on the i5-10310U), so guests run close to native speed.
- It is all in Fedora's repos, so dnf keeps it updated. The KVM kernel modules ship signed with the Fedora kernel: nothing here touches Secure Boot (no akmods, unlike VirtualBox).
- Two things trip people up on this setup: VM disk images fragment on Btrfs unless copy-on-write is off for their folder, and plain `virsh` talks to a different libvirt instance than virt-manager does. Both are covered below.

## 🔧 Steps

> [!NOTE]
> Every step starts with a read-only check and is safe to re-run. If the check shows the step is already done, skip the change.

### 1. Check the CPU and the KVM module

Counts the CPU lines that list a virtualization flag (`vmx` on Intel, `svm` on AMD). Anything above 0 is fine (the author's machine prints 16: 8 threads, 2 lines each). **[🧪 tested]**

```console
$ grep -cE 'vmx|svm' /proc/cpuinfo
```

Lists the loaded KVM kernel modules. Expect `kvm_intel` and `kvm`. If nothing shows, enable virtualization (VT-x) in the BIOS. **[🧪 tested]**

```console
$ lsmod | grep kvm
```

### 2. Install

Check first. **[🧪 tested]**

```console
$ rpm -q libvirt-daemon-kvm virt-manager qemu-kvm
$ dnf group info virtualization
```

`package ... is not installed` means a fresh install. The group's ID is `virtualization`; it is hidden from `dnf group list`, but installing by ID works. It brings libvirt (`libvirt-daemon-kvm`, `libvirt-daemon-config-network`), QEMU (`qemu-kvm`), `virt-manager`, `virt-viewer` and `virt-install`. Skip the optional packages. **[📖 docs-verified]**

```console
$ sudo dnf group install virtualization
```

Optional, for Windows 11 guests (virtual TPM and UEFI Secure Boot firmware). Check first with `rpm -q swtpm edk2-ovmf`; install only what is missing. **[📖 docs-verified]**

```console
$ sudo dnf install swtpm edk2-ovmf
```

### 3. No daemon to enable

Current libvirt uses small **modular daemons** (`virtqemud`, `virtnetworkd` and others) that systemd starts on demand through sockets, the first time something connects. You enable nothing. Do **not** enable the old `libvirtd.service` next to them. Shows the sockets after the install. **[📖 docs-verified]**

```console
$ systemctl list-sockets 'virt*'
```

### 4. Groups and the system connection

virt-manager manages VMs through the *system* connection (`qemu:///system`: VMs owned by root, with a NAT network). Group membership lets you use it without a password prompt each time.

**Which groups you need.** Guides for other distros often tell you to join several groups. On Fedora, one is enough:

| Group | Needed? | Why |
| --- | --- | --- |
| `libvirt` | **Yes** | Lets you manage system VMs and networks without a password. The only group this chapter adds. |
| `wheel` | Already yours if chapter 00 showed it | Lets you use `sudo`. |
| `kvm` | No | Fedora's udev rules make `/dev/kvm`, `/dev/vhost-net` and `/dev/net/tun` usable by everyone (mode `0666`). The only `kvm`-only device is `/dev/udmabuf`, used by *session* VMs with GPU-accelerated display. Join it only if you run those. |
| `qemu` | Never | A service account. libvirt runs system VMs as this user; people should not be in it. |
| `video`, `render`, `input` | No | Your desktop login already gives your session access to the GPU and input devices. |

Check the device permissions yourself. The first column should read `crw-rw-rw-` for all three. **[🧪 tested]**

```console
$ ls -l /dev/kvm /dev/vhost-net /dev/net/tun
```

Check your groups (`libvirt` in the list means done). **[🧪 tested]**

```console
$ id -nG
```

Adds you to the group. Log out and back in afterwards, then check again. **[📖 docs-verified]**

```console
$ sudo usermod -aG libvirt $USER
```

> [!WARNING]
> Treat the `libvirt` group as root-equivalent for VM management: a member can create VMs that read the host's disks. Add only your own account.

**`virsh` gotcha.** Plain `virsh` as a user connects to your private *session* instance (`qemu:///session`), not the system one, so it shows no VMs and no `default` network. virt-manager is not affected: it connects to the system instance by default. Add `-c qemu:///system` to every call (used below), or make it the default as described next. **[🧪 tested]**

```console
$ virsh uri
$ virsh -c qemu:///system list --all
```

`virsh uri` prints the connection plain `virsh` uses: `qemu:///session` until you set the default below.

#### Optional: make `qemu:///system` the default in every shell

libvirt's tools read the `LIBVIRT_DEFAULT_URI` environment variable. Set it once per shell, in the same per-topic folders chapter 09 uses, so each setting lives in one small file you can delete later. This machine has two interactive shells, bash and fish; `/etc/shells` also lists `sh` and `tmux`, but `sh` is bash in POSIX mode and `tmux` starts your normal shell, so they need nothing extra.

bash reads every file in `~/.bashrc.d/` when an interactive shell starts (Fedora's default `~/.bashrc` does this). **[🧪 tested]**

```console
$ mkdir -p ~/.bashrc.d
$ echo 'export LIBVIRT_DEFAULT_URI=qemu:///system' > ~/.bashrc.d/50-libvirt.sh
```

fish reads every file in `~/.config/fish/conf.d/` at startup. `set -gx` makes it a global, exported variable. Use a file rather than `set -Ux`: a universal variable is stored in fish's own database, where you can't see or back it up with your dotfiles. **[🧪 tested]**

```console
$ mkdir -p ~/.config/fish/conf.d
$ echo 'set -gx LIBVIRT_DEFAULT_URI qemu:///system' > ~/.config/fish/conf.d/50-libvirt.fish
```

Both commands work as written in bash and in fish. Open a new terminal tab, then check each shell. Every line should print `qemu:///system`. **[🧪 tested]**

```console
$ bash -ic 'echo $LIBVIRT_DEFAULT_URI'
$ fish -c 'echo $LIBVIRT_DEFAULT_URI'
$ virsh uri
```

> [!NOTE]
> These files only affect interactive shells. Scripts and cron or systemd jobs don't read them, so keep `-c qemu:///system` in anything you automate. To reach your private session instance after setting the default, use `virsh -c qemu:///session`.

### 5. The default NAT network

libvirt ships a `default` network (`virbr0`, 192.168.122.0/24) that gives guests internet access through your host. Check first. **[📖 docs-verified]**

```console
$ virsh -c qemu:///system net-list --all
```

Expect `default` as `active` with autostart `yes`. Only if it shows `inactive` or autostart `no`: **[📖 docs-verified]**

```console
$ virsh -c qemu:///system net-start default
$ virsh -c qemu:///system net-autostart default
```

### 6. Btrfs: turn off copy-on-write for VM images

Your root is Btrfs, which copies data on every write. A VM disk rewrites small pieces constantly, so the image file ends up in thousands of fragments and slows down. The fix is the No_COW attribute (`C`) on the images folder. It only affects files created **after** it is set, so do it now while the folder is empty. libvirt creates the folder (package `libvirt-daemon-common`) but does not set this attribute itself. Only root can read this folder, so the checks need `sudo` too. Check first (`C` in the output means done). **[📖 docs-verified]**

```console
$ sudo ls -A /var/lib/libvirt/images
$ sudo lsattr -d /var/lib/libvirt/images
```

If `sudo ls -A` prints nothing, set the attribute and check it. **[📖 docs-verified]**

```console
$ sudo chattr +C /var/lib/libvirt/images
$ sudo lsattr -d /var/lib/libvirt/images
```

Trade-off: No_COW files are not compressed or checksummed, and Btrfs snapshots of them lose some efficiency. For light, occasional VM use you can skip this step.

### 7. Validate the host

Runs libvirt's own host check. **[📖 docs-verified]**

```console
$ virt-host-validate qemu
```

Expect `PASS` for hardware virtualization, `/dev/kvm`, `/dev/vhost-net`, `/dev/net/tun` and cgroups. A few `WARN` lines are normal on a laptop. These are fine: `IOMMU appears to be disabled` (only needed for passing PCI devices to a VM), the secure guest support line, and optional device checks such as SGX. Do not add kernel arguments for them. A `FAIL` on KVM means VT-x is off in the BIOS.

### 8. Firewall

libvirt puts `virbr0` in its own `libvirt` zone, so guest DHCP, DNS and NAT work whatever the default zone is. Leave it alone (see [07 Firewall](07-firewalld.md)). With the network active, expect `libvirt` listed next to `public`. **[📖 docs-verified]**

```console
$ firewall-cmd --get-active-zones
```

### 9. Your first VM

Open **Virtual Machine Manager** from the application menu, choose **New VM**, then **Local install media (ISO)** and pick the ISO. Sizing for this 16 GB laptop: for a Linux guest, 2 vCPUs and 4 GB RAM; for Windows 11, 4 GB and 2 to 4 vCPUs, a 64 GB thin disk, a TPM (Emulated, CRB, 2.0) and the Secure Boot UEFI firmware (`OVMF_CODE.secboot`). Keep at least 6 to 8 GB free for the host, and do not give guests more than half your RAM in total. Windows also needs virtio drivers ([Fedora guide](https://docs.fedoraproject.org/en-US/quick-docs/creating-windows-virtual-machines-using-virtio-drivers/)).

## ✅ Verify

```console
$ grep -cE 'vmx|svm' /proc/cpuinfo
$ lsmod | grep kvm
$ id -nG | grep libvirt
$ virsh -c qemu:///system net-list --all
$ virt-host-validate qemu
$ sudo lsattr -d /var/lib/libvirt/images
```

The first three are **[🧪 tested]** (the group check after step 4). Expect a number above 0, the `kvm` modules, `libvirt` in your groups, `default` active, the PASS lines (WARN for IOMMU is fine) and `C` in the attributes. The last three are **[📖 docs-verified]**.

## ⏪ Undo

Use only the parts you want to undo. **[📖 docs-verified]**

Removes the packages and your group membership (log out afterwards). Your VM disk images in `/var/lib/libvirt/images` stay on disk until you delete them.

```console
$ sudo dnf group remove virtualization
$ sudo gpasswd -d $USER libvirt
```

Removes the optional default-connection setting from both shells (open a new tab afterwards).

```console
$ rm -f ~/.bashrc.d/50-libvirt.sh ~/.config/fish/conf.d/50-libvirt.fish
```

Removes the No_COW attribute from the folder, only if it is empty (it does not change existing files).

```console
$ sudo chattr -C /var/lib/libvirt/images
```

## 📚 Sources

- Fedora, Virtualization getting started: https://docs.fedoraproject.org/en-US/quick-docs/virtualization-getting-started/
- libvirt daemons (modular, socket activation): https://libvirt.org/daemons.html
- `virt-host-validate`: https://libvirt.org/manpages/virt-host-validate.html
- `virsh` (`net-start`, `net-autostart`, connection URIs): https://libvirt.org/manpages/virsh.html
- Default network: https://libvirt.org/formatnetwork.html
- libvirt and firewalld: https://libvirt.org/firewall.html
- virt-manager: https://virt-manager.org
- Btrfs, No_COW / `chattr +C`: https://btrfs.readthedocs.io/en/latest/ , `man chattr`
- Windows guests with virtio drivers: https://docs.fedoraproject.org/en-US/quick-docs/creating-windows-virtual-machines-using-virtio-drivers/
- `dnf5 group --help`

🏠 [README](../README.md) · ⬅️ Previous: [🦭 11 Containers](11-containers.md) · Next: [🔐 13 Hardening](13-hardening.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
