# 🔄 02 Updates and firmware

🏠 [README](../README.md) · ⬅️ Previous: [⚡ 01 dnf configuration](01-dnf-config.md) · Next: [📦 03 Repositories](03-repositories.md) ➡️

## 🎯 What

Bring all packages up to date, reboot, then install firmware updates (BIOS, Embedded Controller, Intel ME, Thunderbolt, Secure Boot key databases) from LVFS using `fwupd`.

## 💡 Why

- Fresh installs are usually behind: the installer image is weeks old. Updating first means everything later in this guide builds on current packages.
- Firmware comes after the reboot so `fwupd` and `fwupd-efi` themselves are current.
- Firmware updates ship fixes for security, battery and Thunderbolt issues that no package update can deliver.

## 🔧 Steps

> [!NOTE]
> Every command here is safe to re-run. When everything is already current, they do nothing. If a step says there is nothing to update, you are done with it.

### 1. Check for pending package updates

Lists pending updates without changing anything. Exit code 100 means updates exist, 0 means none. **[🧪 tested]**

```console
$ dnf check-upgrade
```

### 2. Upgrade packages

Refreshes repository metadata and installs every available update. **[📖 docs-verified]**

```console
$ sudo dnf upgrade --refresh
```

If it says "Nothing to do", skip to step 3.

<details>
<summary>Alternative: offline update (safer for big updates)</summary>

An offline update downloads and stages everything, then reboots into a minimal environment that installs it. Nothing is replaced under your running apps or Plasma session, which is why it is the safer choice after a long gap between updates or when Plasma and Qt libraries are in the update. **[📖 docs-verified]**

```console
$ sudo dnf upgrade --offline --refresh
$ sudo dnf offline reboot
```

KDE Discover offers a similar apply-on-restart flow. Do not mix the two: check `sudo dnf offline status` first, and do not run an online `dnf upgrade` while an offline update is staged. `sudo dnf offline clean` cancels a staged update. Do not use the dnf4 `system-upgrade` commands; those are for release upgrades.

</details>

### 3. Reboot if needed

Prints whether a reboot is required (new kernel, glibc and so on). Read-only; a non-zero exit code means a reboot is needed. **[🧪 tested]**

```console
$ dnf needs-restarting -r
```

If it says a reboot is required, restart. **[📖 docs-verified]**

```console
$ sudo reboot
```

### 4. Check for firmware updates

Downloads the latest LVFS firmware metadata. "Metadata is up to date" is normal if it ran in the last 24 hours (a daily timer does it too). **[📖 docs-verified]**

```console
$ fwupdmgr refresh
```

Lists firmware updates per device. Read-only. It exits with code 2 when there is nothing to update; that is not an error. **[🧪 tested]**

```console
$ fwupdmgr get-updates
```

If it reports no updates, you are done with firmware.

### 5. Install firmware updates

> [!WARNING]
> Plug the laptop into AC power and do not interrupt the update. A BIOS update can take several minutes, show a progress screen and reboot more than once. Do not power off, close the lid or unplug.

Installs the offered updates, asks for confirmation and reboots to apply them if needed. **[📖 docs-verified]**

```console
$ fwupdmgr update
```

Accept the "UEFI dbx" and "KEK CA" entries too; they are Secure Boot key database updates, and safe to install even if you keep Secure Boot off. Do not use `--force` and do not enable the `lvfs-testing` remote.

**With Secure Boot or disk encryption:** skip this part if you use neither. UEFI capsule updates work with Secure Boot on or off. Fedora ships a signed fwupd EFI binary (`fwupdx64.efi`), and fwupd loads it through shim when Secure Boot is enabled, per the fwupd uefi-capsule README. **[📖 docs-verified]** The capsule is staged on the EFI system partition (`/boot/efi`), which is not encrypted, so an encrypted root is not involved. That last point is inference (the README does not mention LUKS), but it matches this machine's layout.

- **No encryption:** nothing special is needed.
- **LUKS with a passphrase** (what Fedora's installer sets up, as on this machine): nothing special is needed.
- **LUKS bound to the TPM** (`systemd-cryptenroll --tpm2`): firmware and Secure Boot key (dbx/KEK) updates can change the TPM's PCR measurements, so automatic unlock may fail once. Keep your passphrase or recovery key handy. This is inference from how TPM sealing works, not from the fwupd docs.

<details>
<summary>Alternative: firmware in KDE Discover</summary>

Discover lists `fwupd` firmware updates next to package updates on its Updates page. Select them and apply. It is the same mechanism as the command line, just with a GUI.

</details>

## ✅ Verify

Lists devices `fwupd` manages with their versions. Read-only. **[🧪 tested]**

```console
$ fwupdmgr get-devices
```

Shows the result of past firmware updates; run it after the reboot that applied one. **[📖 docs-verified]**

```console
$ fwupdmgr get-history
```

On this machine "Internal SPI Controller: firmware has been locked" is normal, and so is a harmless "Unknown Device GPIO\ID_INT34BB". For packages, `dnf check-upgrade` should report nothing pending.

## ⏪ Undo

- **Packages:** `dnf history list` shows past transactions. `sudo dnf history undo last` can reverse the last one, but it is risky for big updates (it may need older packages that are no longer in the repos). Prefer fixing forward. **[📖 docs-verified]**
- **Firmware:** generally not undoable. `fwupdmgr downgrade` works only where the vendor allows it, and BIOS usually does not. Treat firmware updates as one-way.

## 📚 Sources

- dnf5 `upgrade` command: https://github.com/rpm-software-management/dnf5/blob/main/doc/commands/upgrade.8.rst
- dnf5 `offline` command: https://github.com/rpm-software-management/dnf5/blob/main/doc/commands/offline.8.rst
- dnf5 `needs-restarting`: https://dnf5.readthedocs.io/en/latest/dnf5_plugins/needs_restarting.8.html
- dnf5 command reference (`check-upgrade`): https://dnf5.readthedocs.io/en/latest/dnf5.8.html
- `fwupdmgr`: https://fwupd.github.io/libfwupdplugin/fwupdmgr.html
- fwupd uefi-capsule plugin (shim, ESP): https://github.com/fwupd/fwupd/blob/main/plugins/uefi-capsule/README.md
- LVFS / fwupd: https://fwupd.org/
- ThinkPad X1 Carbon entries on LVFS: https://fwupd.org/lvfs/search?value=thinkpad+x1+carbon

🏠 [README](../README.md) · ⬅️ Previous: [⚡ 01 dnf configuration](01-dnf-config.md) · Next: [📦 03 Repositories](03-repositories.md) ➡️

---

*Part of [Fedora 45 KDE Setup: Beyond Post-Install](../README.md) by [rezas44](https://github.com/rezas44), written with [Claude Code](https://claude.com/claude-code). Licensed under [CC BY-SA 4.0](LICENSE).*
